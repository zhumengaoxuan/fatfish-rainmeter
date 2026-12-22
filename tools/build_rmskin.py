#!/usr/bin/env python3
"""Build a clean, public FatFishNote .rmskin package.

The package is built from an allow-list of runtime files only:
  FatFishNote.ini, LICENSE, README.md, @Resources/, imgpicker/, settings/

Never included: docs/, tools/, .git/, backups, logs, local city data, real
notes/favorites, Skland local config, anime cache, ui state.

Before zipping, the script verifies that no absolute Windows paths, local
user names or the author's home city coordinates leaked into the package.

The resulting .rmskin follows Rainmeter's installer format: a normal zip
with an RMSKIN.ini plus a 16-byte trailer at EOF:
  uint64 LE = zip byte length (excluding trailer)
  b"\\x00RMSKIN\\x00"
"""
from __future__ import annotations

import argparse
import hashlib
import re
import shutil
import struct
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_ROOT = ROOT
TRAILER_MAGIC = b"\x00RMSKIN\x00"
ALLOWED_TOP = ["FatFishNote.ini", "LICENSE", "README.md", "@Resources", "imgpicker", "settings"]

PRIVATE_REL = {
    "@Resources/city.txt",
    "@Resources/skland.local.txt",
    "@Resources/skland_sign.txt",
    "@Resources/notes.txt",
    "@Resources/favorites.txt",
    "@Resources/favorites_deleted.txt",
    "@Resources/autonote.txt",
    "@Resources/anime.txt",
    "@Resources/ui_state.txt",
    "@Resources/imgpick_result.txt",
    "@Resources/img/scan.log",
}
# Files that must not exist in the final package (recreated from templates).
RECREATE_TEMPLATES = {
    "@Resources/notes.txt": "@Resources/notes.template.txt",
    "@Resources/autonote.txt": "@Resources/autonote.template.txt",
}
FIXED_TEMPLATES = {
    "@Resources/favorites.txt": b"#FatFishNote favorites v1\r\n",
    "@Resources/favorites_deleted.txt": b"#FatFishNote deleted v1\r\n",
}
BAD_PATTERNS = [
    (re.compile(r"(?<![A-Za-z0-9])[A-Za-z]:[\\/]"), "absolute drive path"),
    (re.compile(r"\\Users\\", re.I), "Users path"),
    (re.compile(r"\\AppData\\", re.I), "AppData path"),
    (re.compile(r"ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}"), "credential-like token"),
]


def load_local_deny():
    """Optional git-ignored word list kept outside the public repo."""
    p = ROOT / "tools" / "private-terms.local.txt"
    if not p.exists():
        return []
    out = []
    for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if line:
            out.append((re.compile(re.escape(line)), "local private term"))
    return out


def read_meta():
    raw = (ROOT / "FatFishNote.ini").read_bytes().decode("utf-16")
    meta = {}
    for key in ("Name", "Author", "Version", "Information"):
        m = re.search(rf"^{key}=(.*)$", raw, re.M)
        meta[key] = m.group(1).strip() if m else ""
    if not meta["Version"]:
        raise SystemExit("Version not found in FatFishNote.ini")
    return meta


def should_copy(rel: str) -> bool:
    rel = rel.replace("\\", "/")
    if rel in PRIVATE_REL:
        return False
    parts = rel.split("/")
    name = parts[-1]
    low = name.lower()
    if any(x in low for x in (".bak", ".broken", ".tmp", ".log", ".rmskin", ".pre-cleanup", ".old", ".orig")):
        return False
    if any(p.startswith(".") for p in parts):
        return False
    return True


def stage_package(stage: Path) -> Path:
    skin = stage / "Skins" / "FatFishNote"
    skin.mkdir(parents=True)
    for top in ALLOWED_TOP:
        src = ROOT / top
        if not src.exists():
            continue
        if src.is_file():
            dst = skin / top
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
        else:
            for p in sorted(src.rglob("*")):
                if not p.is_file():
                    continue
                rel = p.relative_to(ROOT).as_posix()
                if not should_copy(rel):
                    continue
                dst = skin / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(p, dst)

    res = skin / "@Resources"
    for rel, tpl in RECREATE_TEMPLATES.items():
        src = ROOT / tpl
        if not src.exists():
            raise SystemExit(f"missing template: {tpl}")
        (skin / rel).write_bytes(src.read_bytes())
    for rel, body in FIXED_TEMPLATES.items():
        (skin / rel).write_bytes(body)

    recreated = set(RECREATE_TEMPLATES) | set(FIXED_TEMPLATES)
    for rel in PRIVATE_REL - recreated:
        p = skin / rel
        if p.exists():
            p.unlink()
    return skin


def scan_stage(skin: Path):
    hits = []
    for p in sorted(skin.rglob("*")):
        if not p.is_file() or p.suffix.lower() in (".png", ".jpg", ".jpeg", ".ico", ".webp"):
            continue
        b = p.read_bytes()
        if b[:2] in (b"\xff\xfe", b"\xfe\xff"):
            s = b.decode("utf-16", "replace")
        else:
            try:
                s = b.decode("utf-8")
            except UnicodeDecodeError:
                s = b.decode("gbk", "replace")
        for i, line in enumerate(s.splitlines(), 1):
            for pat, label in BAD_PATTERNS + load_local_deny():
                if pat.search(line):
                    hits.append(f"{p.relative_to(skin).as_posix()}:{i} [{label}] {line.strip()[:120]}")
    return hits


def build(out_path: Path, version_override: str | None = None):
    meta = read_meta()
    name = meta["Name"] or "FatFishNote"
    author = meta["Author"] or "FatFish"
    version = version_override or meta["Version"]
    stage = Path(tempfile.mkdtemp(prefix="fatfish_rmskin_"))
    try:
        skin = stage_package(stage)
        bad = scan_stage(skin)
        if bad:
            print("PACKAGE REJECTED: sensitive content found", file=sys.stderr)
            print("\n".join(bad[:30]), file=sys.stderr)
            raise SystemExit(2)

        ini = [
            "[rmskin]",
            f"Name={name}",
            f"Author={author}",
            f"Version={version}",
            "Description=桌面便签板：按日期分列、独立配色、自动便签与收藏库",
            "LoadType=Skin",
            "Load=FatFishNote\\FatFishNote.ini",
            "MinimumRainmeter=5.0",
            "MinimumWindows=10.0",
            "",
        ]
        (stage / "RMSKIN.ini").write_bytes("\r\n".join(ini).encode("gbk"))

        out_path.parent.mkdir(parents=True, exist_ok=True)
        tmp = out_path.with_suffix(out_path.suffix + ".tmp")
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
            z.write(stage / "RMSKIN.ini", "RMSKIN.ini")
            for p in sorted(stage.rglob("*")):
                if not p.is_file():
                    continue
                arc = p.relative_to(stage).as_posix()
                if arc == "RMSKIN.ini":
                    continue
                z.write(p, arc)
        size = tmp.stat().st_size
        with open(tmp, "ab") as fh:
            fh.write(struct.pack("<Q", size))
            fh.write(TRAILER_MAGIC)
        tmp.replace(out_path)

        # verify archive + trailer
        raw = out_path.read_bytes()
        assert raw[-8:] == TRAILER_MAGIC
        zlen = struct.unpack("<Q", raw[-16:-8])[0]
        assert zlen == len(raw) - 16
        with zipfile.ZipFile(out_path) as z:
            names = z.namelist()
            assert z.testzip() is None
            assert "RMSKIN.ini" in names
        sha = hashlib.sha256(raw).hexdigest()
        print(f"built {out_path} ({len(raw)//1024} KB, {len(names)} entries)")
        print(f"version={version} sha256={sha}")
        print(f"scan: 0 sensitive hits")
        return out_path
    finally:
        shutil.rmtree(stage, ignore_errors=True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=None)
    ap.add_argument("--version", default=None)
    args = ap.parse_args()
    meta = read_meta()
    out = Path(args.out) if args.out else OUT_ROOT / "dist" / f"FatFishNote_v{args.version or meta['Version']}.rmskin"
    build(out, args.version)
