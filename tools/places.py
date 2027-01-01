"""Read the pinned v0 Roblox place without re-encoding unrelated chunks."""
from collections import defaultdict
from dataclasses import dataclass
from compression import zstd
import hashlib
import struct
import uuid

BASELINE = "ec5c79c5ea17ec6ab137fe2089f8fd5cbc6c3dddb2f628e33cff69d2193294c5"


def check(condition, code):
    if not condition:
        raise ValueError(code)


def uint(value):
    return struct.pack("<I", value)


def read_uint(data, offset):
    return struct.unpack_from("<I", data, offset)[0]


def string(data):
    return uint(len(data)) + data


def strings(data, count):
    data = memoryview(data)
    result = []
    for _ in range(count):
        size = read_uint(data, 0)
        result.append(bytes(data[4:4+size]))
        data = data[4+size:]
    check(not data, "STRING_TRAILING")
    return result


def references(data, count):
    check(len(data) == count * 4, "REF_WIDTH")
    last = 0
    result = []
    for row in zip(*(data[i*count:(i+1)*count] for i in range(4))):
        code = int.from_bytes(row, "big")
        last += (code >> 1) ^ -(code & 1)
        result.append(last)
    return result


def encode_refs(refs):
    rows = []
    last = 0
    for ref in refs:
        delta = ref - last
        rows.append(((delta << 1) ^ (delta >> 31)).to_bytes(4, "big"))
        last = ref
    return bytes(v for column in zip(*rows) for v in column)


@dataclass
class Chunk:
    kind: bytes
    data: bytes
    original: bytes

    def write(self):
        if self.original:
            return self.original
        return self.kind + struct.pack("<III", 0, len(self.data), 0) + self.data

    def replace(self, payload):
        if self.data != payload:
            self.original = b""
            self.data = payload


def chunks(data):
    offset = 32
    total = 0
    while offset < len(data):
        kind, packed, size, reserved = struct.unpack_from("<4sIII", data, offset)
        end = offset + 16 + (packed or size)
        check(not reserved and end <= len(data), "CHUNK_SIZE")
        total += size
        check(total <= 100_000_000, "PLACE_LIMIT")
        payload = data[offset+16:end]
        if packed:
            payload = zstd.decompress(payload)
        check(len(payload) == size, "DECOMPRESS")
        yield Chunk(kind, payload, data[offset:end])
        offset = end
    check(kind == b"END\0", "NO_END")


class Place:
    def __init__(self, data, *, pinned=True):
        if pinned:
            check(hashlib.sha256(data).hexdigest() == BASELINE, "BASELINE_HASH")
        check(data.startswith(b"<roblox!\x89\xff\r\n\x1a\n\0\0"), "FORMAT")
        self.header = data[:32]
        self.count = read_uint(data, 20)
        self.chunks = list(chunks(data))
        self.groups = {}
        self.ids = {}
        self.props = defaultdict(dict)
        self.paths = {}
        self.added = defaultdict(list)
        names = {}
        for chunk in self.chunks:
            buf = chunk.data
            if chunk.kind == b"INST":
                key = buf[:4]
                end = 8 + read_uint(buf, 4)
                cls = buf[8:end].decode()
                count = read_uint(buf, end+1)
                self.groups[cls] = chunk
                self.ids[key] = references(buf[end+5:end+5+count*4], count)
            elif chunk.kind == b"PROP":
                end = 8 + read_uint(buf, 4)
                prop = buf[8:end].decode()
                key = buf[:4]
                self.props[key][prop] = (chunk, end+1)
                if prop == "Name":
                    ids = self.ids[key]
                    for ref, name in zip(ids, strings(buf[end+1:], len(ids))):
                        names[ref] = name.decode()
            elif chunk.kind == b"PRNT":
                self.parent_chunk = chunk
                check(buf[:5] == b"\0" + uint(self.count), "PARENT_COUNT")
                children = references(buf[5:5+self.count*4], self.count)
                parents = references(buf[5+self.count*4:], self.count)
                self.parents = dict(zip(children, parents))
        check(len(names) == self.count == len(self.parents), "INSTANCE_COUNT")
        check(len(self.groups) == read_uint(data, 16), "CLASS_COUNT")
        for ref in names:
            parts = []
            cursor = ref
            while cursor != -1:
                check(len(parts) < 64, "PARENT_CYCLE")
                parts.append(names[cursor])
                cursor = self.parents[cursor]
            self.paths[ref] = ".".join(reversed(parts))
        self.next_ref = max(names)+1

    def prop(self, cls, prop):
        key = self.groups[cls].data[:4]
        chunk, start = self.props[key][prop]
        return chunk, start, self.ids[key]

    def change(self, cls, prop, transform):
        chunk, start, ids = self.prop(cls, prop)
        kind = chunk.data[start-1]
        check(kind in (1, 2), "PROPERTY_KIND")
        values = strings(chunk.data[start:], len(ids)) if kind == 1 else list(chunk.data[start:])
        changed = [transform(self.paths[ref], val) for ref, val in zip(ids, values)]
        payload = b"".join(map(string, changed)) if kind == 1 else bytes(changed)
        chunk.replace(chunk.data[:start] + payload)

    def add(self, parent, cls, name, source):
        check(cls in ("Script", "ModuleScript", "LocalScript"), "CLASS")
        path = parent + "." + name
        check(path not in self.paths.values(), "DUPLICATE_PATH")
        refs = [ref for ref, value in self.paths.items() if value == parent]
        check(len(refs) == 1, "AMBIGUOUS_PARENT")
        ref = self.next_ref
        self.next_ref += 1
        self.parents[ref] = refs[0]
        self.paths[ref] = path
        self.added[cls].append((ref, name, source, path))

    def extend(self, cls, entries):
        group = self.groups[cls]
        key = group.data[:4]
        ids = self.ids[key]
        extra = [row[0] for row in entries]
        offset = 9+len(cls)
        check(group.data[offset-1] == 0, "SERVICE")
        group.replace(group.data[:offset] + uint(len(ids)+len(extra)) + encode_refs(ids+extra))
        for prop, (chunk, start) in self.props[key].items():
            kind = chunk.data[start-1]
            old = chunk.data[start:]
            if kind == 1 or kind == 28:
                values = []
                for _, name, source, path in entries:
                    if prop == "Name":
                        value = name.encode()
                    elif prop == "Source":
                        value = source.encode()
                    elif prop == "ScriptGuid":
                        value = ("{" + str(uuid.uuid5(uuid.NAMESPACE_URL, path)).upper() + "}").encode()
                    else:
                        check(prop in ("LinkedSource", "Tags", "AttributesSerialize", "SerializedOverrides"), "STRING_PROP")
                        value = b""
                    values.append(string(value))
                payload = old + b"".join(values)
            elif kind == 2:
                payload = old + bytes(len(extra))
            else:
                width = {18: 4, 27: 8, 31: 16, 33: 8}[kind]
                check(len(old) == width*len(ids), "PROP_WIDTH")
                rows = list(zip(*(old[i*len(ids):(i+1)*len(ids)] for i in range(width))))
                for _, _, _, path in entries:
                    if prop == "UniqueId":
                        row = hashlib.sha256(path.encode()).digest()[:16]
                    elif prop == "SourceAssetId":
                        row = bytes(7) + b"\1"
                    else:
                        row = bytes(width)
                    rows.append(row)
                payload = bytes(v for col in zip(*rows) for v in col)
            chunk.replace(chunk.data[:start] + payload)

    def write(self):
        for cls, entries in self.added.items():
            self.extend(cls, entries)
        count = len(self.parents)
        self.parent_chunk.replace(b"\0" + uint(count) + encode_refs(self.parents) +
                                  encode_refs(self.parents.values()))
        return self.header[:20] + uint(count) + self.header[24:] + b"".join(c.write() for c in self.chunks)
