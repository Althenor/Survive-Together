"""Shared helpers: Lua 5.1 runtime and a static scan of global names from compiled bytecode."""
import struct
from pathlib import Path

import lupa.lua51 as lua51

BENCH = Path(__file__).resolve().parent.parent
ENV_FILE = BENCH / "Workspace" / "References" / "dst-lua-names.json"
GETGLOBAL, SETGLOBAL = 5, 7


def active_sandbox():
    """Newest Workspace/Testing/vX.Y.Z/P# folder."""
    found = []
    for p in (BENCH / "Workspace" / "Testing").glob("v*/P*"):
        ver = tuple(int(n) for n in p.parent.name[1:].split("."))
        found.append((ver, int(p.name[1:]), p))
    if not found:
        raise SystemExit("no Workspace/Testing/vX.Y.Z/P# sandbox found")
    return max(found)[2]


class Scanner:
    """Compiles Lua 5.1 source (never runs it) and lists the globals it reads and writes."""

    def __init__(self):
        self.rt = lua51.LuaRuntime(encoding=None)
        self.compile = self.rt.execute(
            b"return function(s, n) local f, e = loadstring(s, n);"
            b" if not f then return nil, e end return string.dump(f) end"
        )

    def globals_of(self, source: bytes, name: str):
        result = self.compile(source, b"@" + name.encode())
        if isinstance(result, tuple):
            raise SyntaxError(result[1].decode(errors="replace"))
        self.b, self.pos = result, 12
        self.int_size, self.size_t = self.b[7], self.b[8]
        reads, writes = {}, {}
        self._function(reads, writes)
        return reads, writes

    def _num(self, size):
        value = int.from_bytes(self.b[self.pos:self.pos + size], "little")
        self.pos += size
        return value

    def _int(self):
        return self._num(self.int_size)

    def _string(self):
        n = self._num(self.size_t)
        value = self.b[self.pos:self.pos + max(0, n - 1)]
        self.pos += n
        return value.decode(errors="replace")

    def _function(self, reads, writes):
        self._string()
        self._int(), self._int()
        self.pos += 4
        n = self._int()
        code = struct.unpack_from(f"<{n}I", self.b, self.pos)
        self.pos += 4 * n
        constants = []
        for _ in range(self._int()):
            kind = self._num(1)
            if kind == 4:
                constants.append(self._string())
            else:
                self.pos += {0: 0, 1: 1, 3: 8}[kind]
                constants.append(None)
        for _ in range(self._int()):
            self._function(reads, writes)
        lines = [self._int() for _ in range(self._int())]
        for _ in range(self._int()):
            self._string(), self._int(), self._int()
        for _ in range(self._int()):
            self._string()
        for i, ins in enumerate(code):
            if ins & 0x3F in (GETGLOBAL, SETGLOBAL):
                target = reads if ins & 0x3F == GETGLOBAL else writes
                target.setdefault(constants[ins >> 14], lines[i] if lines else 0)
