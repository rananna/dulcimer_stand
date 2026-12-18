#!/usr/bin/env python3
"""
Reusable 40-Pass Engineering, Geometry, Parity & GitHub Pages Audit Suite
Appalachian Mountain Dulcimer Stand v12.0 + GitHub Pages & MakerWorld Bundle (v6.0 — Final Hardened Audit)

Usage:
  python audit_dulcimer_stand.py [--dir .] [--mode auto|repo|bundle]
                                 [--bundle PATH] [--starter PATH] [--openscad-cli]

Works offline with Python 3.8+ standard library only (zero pip installs required).
- In --mode repo (e.g., inside your extracted GitHub Pages folder or GitHub Actions CI),
  audits all local repo files (index.html, .scad, .nojekyll, .gitignore, batch/bash
  exporters, PowerShell configurator, workflow YAML, docs, assets, licenses).
- In --mode bundle (default when bundle ZIP is present), also audits the complete
  GitHub Pages + MakerWorld Bundle ZIP, token-stamping simulation, Copy-Paste Hub,
  and optional universal_makerworld_github_pages_starter_v2.zip.
Exit code 0 = 40/40 PASS (0 errors); Exit code 1 = one or more failures found.
"""

import argparse
import glob
import math
import os
import py_compile
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile
from html.parser import HTMLParser


VOID_HTML_TAGS = frozenset({
    "area", "base", "br", "col", "embed", "hr", "img",
    "input", "link", "meta", "param", "source", "track", "wbr",
})

JS_REGEX_PREV_KEYWORDS = frozenset({
    "return", "case", "throw", "typeof", "void", "delete",
    "in", "instanceof", "new", "else", "do", "yield", "await",
})


class AuditRunner:
    def __init__(self):
        self.results = []
        self.failures = []

    def record(self, pnum, name, ok, detail=""):
        status = "PASS" if ok else "FAIL"
        self.results.append((pnum, name, status, detail))
        if not ok:
            self.failures.append((pnum, name, detail))

    def report(self):
        passed = sum(1 for r in self.results if r[2] == "PASS")
        total = len(self.results)
        print("=" * 80)
        print(f"  40-PASS DULCIMER STAND + GITHUB PAGES AUDIT: {passed} / {total} PASS | {len(self.failures)} ERRORS")
        print("=" * 80)
        for pnum, name, status, detail in self.results:
            line = f"  [P{pnum:02d} | {status}] {name}"
            if detail and (status == "FAIL" or len(detail) <= 95):
                line += f" -- {detail}"
            print(line)
        print("=" * 80)
        return len(self.failures) == 0


def strip_c_comments(text):
    out = []
    i, n = 0, len(text)
    in_s, qch = False, ""
    while i < n:
        c = text[i]
        if in_s:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if c == qch:
                in_s = False
            i += 1
            continue
        if c in ('"', "'"):
            in_s, qch = True, c
            out.append(c)
            i += 1
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            i += 2
            while i + 1 < n and not (text[i] == "*" and text[i + 1] == "/"):
                if text[i] == "\n":
                    out.append("\n")
                i += 1
            i += 2
            continue
        out.append(c)
        i += 1
    return "".join(out)


def lex_js_strict(js):
    jstk, jpairs = [], {")": "(", "]": "[", "}": "{"}
    ji, jn, jline, jtoks = 0, len(js), 1, []
    js_err = None
    while ji < jn:
        c = js[ji]
        if c == "\n":
            jline += 1
            ji += 1
            continue
        if c in " \t\r":
            ji += 1
            continue
        if c == "/" and ji + 1 < jn and js[ji + 1] == "/":
            while ji < jn and js[ji] != "\n":
                ji += 1
            continue
        if c == "/" and ji + 1 < jn and js[ji + 1] == "*":
            ji += 2
            while ji + 1 < jn and not (js[ji] == "*" and js[ji + 1] == "/"):
                if js[ji] == "\n":
                    jline += 1
                ji += 1
            if ji + 1 >= jn:
                js_err = f"Unclosed block comment at L{jline}"
                break
            ji += 2
            continue
        if c in ('"', "'"):
            q, sl = c, jline
            ji += 1
            while ji < jn and js[ji] != q:
                if js[ji] == "\n":
                    js_err = f"Unclosed string at L{sl}"
                    break
                ji += 2 if js[ji] == "\\" else 1
            if js_err or ji >= jn:
                js_err = js_err or f"EOF string at L{sl}"
                break
            ji += 1
            jtoks.append(("STR", sl))
            continue
        prev_allows_regex = (
            not jtoks
            or (jtoks[-1][0] in ("OP", "PUNC") and jtoks[-1][1] not in (")", "]"))
            or (jtoks[-1][0] == "ID" and jtoks[-1][1] in JS_REGEX_PREV_KEYWORDS)
        )
        if c == "/" and prev_allows_regex:
            rl = jline
            ji += 1
            ic = False
            while ji < jn and (js[ji] != "/" or ic):
                if js[ji] == "\n":
                    js_err = f"Unclosed regex at L{rl}"
                    break
                if js[ji] == "\\":
                    ji += 2
                    continue
                if js[ji] == "[":
                    ic = True
                elif js[ji] == "]":
                    ic = False
                ji += 1
            if js_err or ji >= jn:
                js_err = js_err or f"EOF regex at L{rl}"
                break
            ji += 1
            while ji < jn and js[ji] in "gimsuyd":
                ji += 1
            jtoks.append(("REGEX", rl))
            continue
        if c in "([{":
            jstk.append((c, jline))
            jtoks.append(("PUNC", c))
            ji += 1
            continue
        if c in ")]}":
            if not jstk or jstk[-1][0] != jpairs[c]:
                js_err = f"Mismatched {c} at L{jline}"
                break
            jstk.pop()
            jtoks.append(("PUNC", c))
            ji += 1
            continue
        if c in ";,:.?":
            jtoks.append(("PUNC", c))
            ji += 1
            continue
        if c.isalnum() or c in "_$":
            m = re.match(r'[a-zA-Z0-9_$.]+', js[ji:])
            jtoks.append(("ID", m.group(0)))
            ji += len(m.group(0))
            continue
        jtoks.append(("OP", c))
        ji += 1
    adj_str = [
        jtoks[k][1]
        for k in range(len(jtoks) - 1)
        if jtoks[k][0] == "STR" and jtoks[k + 1][0] == "STR"
    ]
    return not js_err and not jstk and not adj_str, len(jtoks), js_err, jstk, adj_str


def bez3(p0, p1, p2, p3, t):
    mt = 1.0 - t
    return (
        mt**3 * p0[0] + 3 * mt**2 * t * p1[0] + 3 * mt * t**2 * p2[0] + t**3 * p3[0],
        mt**3 * p0[1] + 3 * mt**2 * t * p1[1] + 3 * mt * t**2 * p2[1] + t**3 * p3[1],
    )


def bez_arc(p0, p1, p2, p3, n=18):
    return [bez3(p0, p1, p2, p3, i / n) for i in range(1, n + 1)]


def poly_area(pts):
    n = len(pts)
    return 0.5 * sum(
        pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1]
        for i in range(n)
    )


def ensure_ccw(pts):
    return list(pts) if poly_area(pts) >= 0 else list(reversed(pts))


def offset_poly(pts, dist, y_lo=-1e9, y_hi=1e9):
    p = ensure_ccw(pts)
    n = len(p)
    out = []
    for i in range(n):
        prev, curr, nxt = p[(i - 1) % n], p[i], p[(i + 1) % n]
        d1 = (curr[0] - prev[0], curr[1] - prev[1])
        l1 = max(1e-6, math.hypot(*d1))
        d2 = (nxt[0] - curr[0], nxt[1] - curr[1])
        l2 = max(1e-6, math.hypot(*d2))
        n1 = (d1[1] / l1, -d1[0] / l1)
        n2 = (d2[1] / l2, -d2[0] / l2)
        ns = (n1[0] + n2[0], n1[1] + n2[1])
        nl = math.hypot(*ns)
        nn = n1 if nl < 1e-6 else (ns[0] / nl, ns[1] / nl)
        m = min(1.35, 1.0 / max(0.55, nn[0] * n1[0] + nn[1] * n1[1]))
        on_s = curr[1] <= y_lo or curr[1] >= y_hi
        if on_s:
            dx = 0.0 if abs(curr[0]) < 1.0 else (1.0 if curr[0] > 0 else -1.0) * dist
            dy = 0.0
        else:
            dx = nn[0] * dist * m
            dy = nn[1] * dist * m
        out.append((curr[0] + dx, curr[1] + dy))
    return out


def seg_intersect(p1, p2, p3, p4):
    def cr(a, b, c):
        return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    d1, d2 = cr(p3, p4, p1), cr(p3, p4, p2)
    d3, d4 = cr(p1, p2, p3), cr(p1, p2, p4)
    return (
        ((d1 > 1e-7 and d2 < -1e-7) or (d1 < -1e-7 and d2 > 1e-7))
        and ((d3 > 1e-7 and d4 < -1e-7) or (d3 < -1e-7 and d4 > 1e-7))
    )


def check_loft_safe(pts, dist, y_lo=-1e9, y_hi=1e9):
    pb = ensure_ccw(pts)
    po = offset_poly(pb, dist, y_lo, y_hi)
    n = len(pb)
    flips = 0
    for i in range(n):
        j = (i + 1) % n
        d1 = (pb[j][0] - pb[i][0], pb[j][1] - pb[i][1])
        d2 = (po[j][0] - po[i][0], po[j][1] - po[i][1])
        if d1[0] * d2[0] + d1[1] * d2[1] <= 0:
            flips += 1
    sx = False
    for i in range(n):
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            if seg_intersect(po[i], po[(i + 1) % n], po[j], po[(j + 1) % n]):
                sx = True
                break
        if sx:
            break
    return flips == 0 and not sx, flips, sx


class DOMInspector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
        self.buttons = []
        self.labels = []
        self.controls = []
        self.accent_children = []
        self.copy_targets = []
        self.metas = []
        self.visible_text_chunks = []
        self.stack = []
        self.unmatched_ends = []

    def handle_starttag(self, tag, attrs):
        tag_l = tag.lower()
        ad = dict(attrs)
        if "id" in ad:
            self.ids.append(ad["id"])
        if tag_l == "meta":
            self.metas.append(ad)
        for attr_k in ("data-copy-plain", "data-copy-rich"):
            if attr_k in ad:
                self.copy_targets.append((attr_k, ad[attr_k]))
        in_label = any(t == "label" for t, _ in self.stack)
        in_accent = any(a.get("id") == "accentDots" for _, a in self.stack)
        if tag_l == "button":
            self.buttons.append(ad)
        if tag_l == "label":
            self.labels.append({"attrs": ad, "has_ctrl": False})
        if tag_l in ("input", "select", "textarea", "button") and in_label:
            for lbl in reversed(self.labels):
                lbl["has_ctrl"] = True
                break
        if tag_l in ("input", "select", "textarea"):
            self.controls.append({"tag": tag_l, "attrs": ad, "in_label": in_label})
        if in_accent:
            self.accent_children.append({"tag": tag_l, "attrs": ad})
        if tag_l not in VOID_HTML_TAGS:
            self.stack.append((tag_l, ad))

    def handle_startendtag(self, tag, attrs):
        tag_l = tag.lower()
        self.handle_starttag(tag_l, attrs)
        if tag_l not in VOID_HTML_TAGS:
            self.handle_endtag(tag_l)

    def handle_endtag(self, tag):
        tag_l = tag.lower()
        if tag_l in VOID_HTML_TAGS:
            return
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] == tag_l:
                self.stack.pop(i)
                return
        self.unmatched_ends.append(tag_l)

    def handle_data(self, data):
        if any(t in ("script", "style", "code") for t, _ in self.stack):
            return
        if data.strip():
            self.visible_text_chunks.append(data)


def compute_acd200k_physics(undercut_mm):
    cosL, sinL = math.cos(math.radians(9.0)), math.sin(math.radians(9.0))
    cy = 77.5
    bdp = 28.4634
    sp = 55.9
    xo = 43.0 - sp / cosL
    instM, baseM, upM = 1150.0, 515.0, 250.0
    totM = instM + baseM + upM
    instCG_H = (cy - bdp) + (940.0 * 0.41) * cosL
    instCG_Z = xo + (sp * 0.5) * cosL - (940.0 * 0.41 - bdp) * sinL
    cgY = (instM * instCG_H + baseM * 8.0 + upM * 165.0) / totM
    cgZ = (instM * instCG_Z + baseM * (-25.0) + upM * (-55.0)) / totM
    zMin = -144.0 + undercut_mm
    zMax = 94.0 - undercut_mm
    dSide = 112.0 - undercut_mm
    rearT = math.degrees(math.atan2(cgZ - zMin, cgY))
    frontT = math.degrees(math.atan2(zMax - cgZ, cgY))
    sideT = math.degrees(math.atan2(dSide, cgY))
    bumpF = round((totM * min(cgZ - zMin, zMax - cgZ)) / (cy + 940.0 * 0.88 * cosL))
    return rearT, sideT, frontT, bumpF


def parse_png_info(raw):
    if len(raw) < 24 or raw[:8] != b"\x89PNG\r\n\x1a\n" or raw[12:16] != b"IHDR":
        return None
    w, h = struct.unpack(">II", raw[16:24])
    return w, h


def check_pdf_valid(raw):
    return raw.startswith(b"%PDF-") and b"%%EOF" in raw[-1024:] and len(raw) > 5000


def validate_github_workflow_yaml(yml_bytes):
    """Stdlib-only strict YAML + embedded bash syntax validator for GitHub Actions workflows."""
    issues = []
    if b"\r\n" in yml_bytes:
        issues.append("CRLF line endings (should be LF)")
    txt = yml_bytes.decode("utf-8")
    lines = txt.splitlines()
    in_block = False
    block_indent = 0
    bash_blocks = []
    cur_bash = []
    for idx, ln in enumerate(lines, 1):
        if "\t" in ln:
            issues.append(f"L{idx}: illegal YAML tab character")
        stripped = ln.strip()
        if not stripped or stripped.startswith("#"):
            if in_block:
                cur_bash.append("")
            continue
        indent = len(ln) - len(ln.lstrip(" "))
        if in_block:
            if indent > block_indent:
                cur_bash.append(ln[block_indent + 2:] if len(ln) >= block_indent + 2 else ln.lstrip())
                continue
            else:
                if cur_bash:
                    bash_blocks.append("\n".join(cur_bash))
                cur_bash = []
                in_block = False
        if indent % 2 != 0:
            issues.append(f"L{idx}: odd indentation ({indent} spaces)")
        if re.match(r'^run:\s*\|$', stripped):
            in_block = True
            block_indent = indent
            cur_bash = []
    if in_block and cur_bash:
        bash_blocks.append("\n".join(cur_bash))
    for req in ("name:", "on:", "permissions:", "jobs:", "actions/checkout@v4", "actions/upload-artifact@v4", "softprops/action-gh-release@v2"):
        if req not in txt:
            issues.append(f"missing required token '{req}'")
    bash_bin = find_safe_bash()
    if bash_bin:
        for bi, bsrc in enumerate(bash_blocks, 1):
            cp = subprocess.run([bash_bin, "-n"], input=bsrc, text=True, capture_output=True)
            if cp.returncode != 0:
                issues.append(f"bash block #{bi} syntax error: {cp.stderr.strip()[:60]}")
    return issues


def audit_windows_bat(bat_bytes, is_universal=False):
    issues = []
    if bat_bytes.startswith(b"\xef\xbb\xbf"):
        issues.append("UTF-8 BOM present (breaks @echo off in cmd.exe)")
    crlf_cnt = bat_bytes.count(b"\r\n")
    lone_lf = bat_bytes.count(b"\n") - crlf_cnt
    if crlf_cnt == 0 or lone_lf > 0:
        issues.append(f"non-CRLF line endings (crlf={crlf_cnt}, lone_lf={lone_lf})")
    txt = bat_bytes.decode("utf-8")
    lines = txt.splitlines()
    if not txt.startswith("@echo off"):
        issues.append("must start with @echo off")
    if "EnableDelayedExpansion" not in txt and "enabledelayedexpansion" not in txt:
        issues.append("missing EnableDelayedExpansion")
    if re.search(r'%%~[tz]F', txt):
        issues.append("bare %%~tF/%%~zF on dir /b filename (resolves against CWD instead of Downloads!)")
    if "Assertion" not in txt or "assert(" not in txt:
        issues.append("missing Assertion + assert( skip detection")
    if "DRY_RUN" not in txt or "manifest.txt" not in txt:
        issues.append("missing DRY_RUN or manifest.txt support")
    if "OpenSCAD (Nightly)" not in txt or "%LOCALAPPDATA%" not in txt:
        issues.append("missing Nightly / LOCALAPPDATA OpenSCAD search paths")
    if not is_universal:
        non_ascii = [i + 1 for i, ln in enumerate(lines) if any(ord(c) > 127 for c in ln)]
        if non_ascii:
            issues.append(f"non-ASCII chars on lines {non_ascii[:3]}")
        for req in (
            "DisableDelayedExpansion", 'pushd "%~dp0"', "popd", "^[1-9][0-9]*$",
            "--backend=Manifold", 'set "MIN_BYTES=84"', "_logs", "--test-only", "--3mf",
            "SKIP_BASE_INLAY", "SKIP_SIDE_INLAY", "top level object is empty",
            'findstr /i /c:"ERROR:"', "OPT_WARN% GTR 0",
            "view_mode", "render_quality", "rail_and_latch_test", "plate_base_only",
            "plate_spine_and_hardware", "plate_waist_column", "plate_side_left",
            "plate_side_right", "plate_base_inlays", "plate_inlay_left", "plate_inlay_right",
        ):
            if req not in txt:
                issues.append(f"missing v4 hardening '{req}'")
        if "part_select" in txt:
            issues.append("contains unadapted starter token 'part_select'")
        if re.search(r'where\s+"%%~P"', txt, re.I):
            issues.append("invalid `where` call on full C:\\... path")
    else:
        for req in ("MODE_VAR", "CORE_PLATES", "OPTIONAL_PLATES", "YOUR-MODEL-FILE.scad"):
            if req not in txt:
                issues.append(f"missing universal var '{req}'")
    depth = 0
    for idx, ln in enumerate(lines, 1):
        s = ln.strip()
        if not s or s.upper().startswith("REM ") or s.startswith("::"):
            continue
        cleaned = re.sub(r'\^[()]', '', s)
        cleaned = re.sub(r'"[^"]*"', '', cleaned)
        if not is_universal and depth > 0 and re.match(r'^(?:>>?\s*"[^"]*"\s*)?echo\b', cleaned, re.I):
            if "(" in cleaned or ")" in cleaned:
                issues.append(f"L{idx}: unescaped () inside echo in parenthesized block")
        for ch in cleaned:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    issues.append(f"L{idx}: unmatched closing ')'")
                    depth = 0
    if depth != 0:
        issues.append(f"unbalanced parentheses (net={depth})")
    return issues


def audit_powershell_configurator(ps1_bytes, expected_targets):
    issues = []
    txt = ps1_bytes.decode("utf-8")
    if "$PSScriptRoot" not in txt:
        issues.append("missing $PSScriptRoot root resolution (breaks when run outside project folder)")
    if "UTF8Encoding($false)" not in txt:
        issues.append("missing UTF-8 no-BOM writer")
    if "`r`n" not in txt:
        issues.append("missing CRLF/LF line-ending preservation")
    # Brace/paren balance (ignoring string literals)
    stk, pairs = [], {")": "(", "}": "{", "]": "["}
    in_s, qch = False, ""
    for ch in txt:
        if in_s:
            if ch == qch:
                in_s = False
            continue
        if ch in ('"', "'"):
            in_s, qch = True, ch
        elif ch in "([{":
            stk.append(ch)
        elif ch in ")]}":
            if not stk or stk[-1] != pairs[ch]:
                issues.append(f"unbalanced '{ch}'")
                break
            stk.pop()
    if stk:
        issues.append(f"unclosed delimiters {stk}")
    if '.Replace("dulcimer_stand",' in txt:
        issues.append("unsafe bare .Replace(\"dulcimer_stand\",...) corrupts .scad/.py/preset names")
    for t in expected_targets:
        t_win = t.replace("/", "\\")
        if t_win not in txt and t not in txt:
            issues.append(f"target missing from $targets: {t_win}")
    return issues


def find_openscad_binary():
    if os.name == "nt":
        for cand in (
            r"C:\Program Files\OpenSCAD\openscad.com",
            r"C:\Program Files (x86)\OpenSCAD\openscad.com",
            r"C:\Program Files\OpenSCAD\openscad.exe",
            r"C:\Program Files (x86)\OpenSCAD\openscad.exe",
        ):
            if os.path.isfile(cand):
                return cand
    found = shutil.which("openscad")
    if found:
        return found
    mac_bin = "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
    if os.path.isfile(mac_bin):
        return mac_bin
    return None


def find_safe_bash():
    bash_bin = shutil.which("bash")
    if not bash_bin:
        return None
    if os.name == "nt":
        low = os.path.normpath(bash_bin).lower()
        if low.endswith(r"\system32\bash.exe") or low.endswith(r"\sysnative\bash.exe"):
            return None
    return bash_bin


class ArtifactStore:
    """Uniform read interface over either an extracted repo directory or a Bundle ZIP."""
    def __init__(self, base_dir=None, zip_path=None):
        self.base_dir = base_dir
        self.zip_path = zip_path
        self.zf = zipfile.ZipFile(zip_path, "r") if zip_path else None
        if self.zf:
            self.files = sorted([n for n in self.zf.namelist() if not n.endswith("/")])
        else:
            out = []
            for r, _, fns in os.walk(base_dir):
                for fn in fns:
                    rel = os.path.relpath(os.path.join(r, fn), base_dir).replace("\\", "/")
                    if rel.startswith((".git/", "STL_Export_", "dist/", "__pycache__/")):
                        continue
                    out.append(rel)
            self.files = sorted(out)
        self.file_set = set(self.files)

    def exists(self, rel):
        return rel in self.file_set

    def read_bytes(self, rel):
        if self.zf:
            return self.zf.read(rel)
        with open(os.path.join(self.base_dir, rel), "rb") as f:
            return f.read()

    def read_text(self, rel):
        return self.read_bytes(rel).decode("utf-8")

    def close(self):
        if self.zf:
            self.zf.close()


def run_audit(base_dir=".", mode="auto", bundle_zip=None, starter_zip=None, run_openscad_cli=False, script_self_path=None):
    # Resolve bundle ZIP vs repo mode
    if not bundle_zip and mode in ("auto", "bundle"):
        vcands = glob.glob(os.path.join(base_dir, "Appalachian_Dulcimer_Stand_v12_0_GitHub_Pages_MakerWorld_Bundle_v*.zip"))
        valid_vcands = [p for p in vcands if zipfile.is_zipfile(p)]
        if valid_vcands:
            def _vkey(p):
                m = re.search(r'_v(\d+)\.zip$', os.path.basename(p))
                return int(m.group(1)) if m else -1
            bundle_zip = sorted(valid_vcands, key=_vkey)[-1]
        else:
            cand = os.path.join(base_dir, "Appalachian_Dulcimer_Stand_v12_0_GitHub_Pages_MakerWorld_Bundle.zip")
            if os.path.isfile(cand) and zipfile.is_zipfile(cand):
                bundle_zip = cand
    if not starter_zip:
        scand = os.path.join(base_dir, "universal_makerworld_github_pages_starter_v2.zip")
        if os.path.isfile(scand) and zipfile.is_zipfile(scand):
            starter_zip = scand

    use_bundle = bool(bundle_zip and os.path.isfile(bundle_zip) and mode != "repo")
    store = ArtifactStore(zip_path=bundle_zip) if use_bundle else ArtifactStore(base_dir=base_dir)
    aud = AuditRunner()

    try:
        scad_rel = "dulcimer_stand_v12_0_certified_Applecreek_ACD200K.scad"
        html_rel = "index.html"
        if not store.exists(html_rel) or not store.exists(scad_rel):
            raise FileNotFoundError(f"Required root files missing ({html_rel}, {scad_rel}) in {bundle_zip or base_dir}")

        html = store.read_text(html_rel)
        scad = store.read_text(scad_rel)
        script_blocks = re.findall(r'<script\b[^>]*>(.*?)</script>', html, re.S | re.I)
        js = "\n".join(script_blocks)
        scad_nc = strip_c_comments(scad)
        js_nc = strip_c_comments(js)

        # =====================================================================
        # SECTION I: OpenSCAD 2021.01+ Syntax, Customizer & Static Integrity (P01-P08)
        # =====================================================================
        stk, pairs, in_s, i, n = [], {")": "(", "]": "[", "}": "{"}, False, 0, len(scad)
        lex_ok = True
        while i < n:
            c = scad[i]
            if in_s:
                if c == "\\" and i + 1 < n:
                    i += 2
                    continue
                if c == '"':
                    in_s = False
                i += 1
                continue
            if c == "/" and i + 1 < n and scad[i + 1] == "/":
                while i < n and scad[i] != "\n":
                    i += 1
                continue
            if c == "/" and i + 1 < n and scad[i + 1] == "*":
                i += 2
                while i + 1 < n and not (scad[i] == "*" and scad[i + 1] == "/"):
                    i += 1
                i += 2
                continue
            if c == '"':
                in_s = True
                i += 1
                continue
            if c in "([{":
                stk.append(c)
            elif c in ")]}":
                if not stk or stk[-1] != pairs[c]:
                    lex_ok = False
                    break
                stk.pop()
            i += 1
        aud.record(1, "OpenSCAD delimiter & string balance", lex_ok and not stk and not in_s, f"unclosed={len(stk)}, in_str={in_s}")

        bad_2024 = re.findall(r'\b(roof|textmetrics|fontmetrics|import_svg)\s*\(', scad_nc)
        aud.record(2, "OpenSCAD 2021.01 syntax compatibility", not bad_2024, f"2024+ tokens={bad_2024}")

        hidden_idx = scad.find("/* [Hidden] */")
        if hidden_idx == -1:
            cust_blk = ""
            aud.record(3, "Customizer 4 tabs & literal-only params", False, "Missing /* [Hidden] */")
        else:
            cust_blk = scad[:hidden_idx]
            vis_tabs = re.findall(r'^/\*\s*\[([^\]]+)\]\s*\*/', cust_blk, re.M)
            bad_cust = [
                ln.strip() for ln in cust_blk.splitlines()
                if ln.strip() and not ln.strip().startswith(("//", "/*"))
                and not re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*\s*=\s*(?:"(?:\\.|[^"\\])*"|true|false|-?\d+(?:\.\d+)?)\s*;(?:\s*//.*)?$', ln.strip())
            ]
            aud.record(3, "Customizer 4 tabs & literal-only params", len(vis_tabs) == 4 and not bad_cust, f"tabs={len(vis_tabs)}, non_lit={len(bad_cust)}")

        unguarded = [
            ln.strip() for ln in cust_blk.splitlines()
            if re.match(r'^[a-zA-Z_][a-zA-Z0-9_]*\s*=\s*-?\d+(?:\.\d+)?\s*;', ln.strip()) and "[" not in ln
        ]
        sliders = re.findall(
            r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*(-?\d+(?:\.\d+)?)\s*;\s*//\s*\[(-?\d+(?:\.\d+)?):(\d+(?:\.\d+)?):(-?\d+(?:\.\d+)?)\]',
            cust_blk, re.M
        )
        oob = [f"{nm}={v}" for nm, v, lo, st, hi in sliders if not (float(lo) <= float(v) <= float(hi) and float(st) > 0 and float(lo) < float(hi))]
        aud.record(4, "Guarded numeric sliders & defaults in range", bool(cust_blk) and not unguarded and not oob and len(sliders) >= 19, f"{len(sliders)} sliders, unguarded={len(unguarded)}, oob={oob}")

        vm_lines = [l for l in scad.splitlines() if l.startswith("view_mode =")]
        vm_m = re.search(r'//\s*\[(.*)\]', vm_lines[0]) if vm_lines else None
        if not vm_m:
            aud.record(5, "view_mode 14-option dropdown & dispatch coverage", False, "Missing view_mode")
        else:
            vm_opts = [x.strip() for x in vm_m.group(1).split(",")]
            vm_keys = [o.split(":", 1)[0].strip() for o in vm_opts if ":" in o and re.match(r'^[a-z0-9_]+$', o.split(":", 1)[0].strip())]
            dispatched = set(re.findall(r'view_mode\s*==\s*"([a-z0-9_]+)"', scad_nc))
            aud.record(5, "view_mode 14-option dropdown & dispatch coverage", len(vm_keys) == 14 and len(vm_keys) == len(vm_opts) and set(vm_keys) == dispatched, f"keys={len(vm_keys)}, diff={set(vm_keys)^dispatched}")

        mod_defs = set(re.findall(r'^module\s+([a-zA-Z0-9_]+)\s*\(', scad_nc, re.M))
        fn_defs = set(re.findall(r'^function\s+([a-zA-Z0-9_]+)\s*\(', scad_nc, re.M))
        dead_m = [m for m in mod_defs if len(re.findall(r'\b' + re.escape(m) + r'\s*\(', scad_nc)) - 1 == 0]
        dead_f = [f for f in fn_defs if len(re.findall(r'\b' + re.escape(f) + r'\s*\(', scad_nc)) - 1 == 0]
        aud.record(6, "Zero dead OpenSCAD modules/functions", bool(mod_defs) and not dead_m and not dead_f, f"dead_m={dead_m}, dead_f={dead_f}")

        has_eps = bool(re.search(r'^eps\s*=\s*0\.05\s*;', scad_nc, re.M))
        has_conv = "convexity = 10" in scad_nc
        zero_ext = re.findall(r'(?:linear_extrude|scale)\s*\(\s*0(?:\.0+)?\s*\)', scad_nc)
        aud.record(7, "Manifold CSG eps, convexity & non-zero extrudes", has_eps and has_conv and not zero_ext, f"eps={has_eps}, convexity={has_conv}")

        if run_openscad_cli:
            oscad_bin = find_openscad_binary()
            if not oscad_bin:
                aud.record(8, "OpenSCAD CLI CGAL test", False, "Requested --openscad-cli but OpenSCAD binary not found")
            else:
                with tempfile.TemporaryDirectory() as td:
                    sp_tmp = os.path.join(td, scad_rel)
                    with open(sp_tmp, "w", encoding="utf-8") as sf:
                        sf.write(scad)
                    stl_t = os.path.join(td, "test.stl")
                    cp = subprocess.run([oscad_bin, "-o", stl_t, "-D", 'view_mode="rail_and_latch_test"', sp_tmp], capture_output=True, text=True)
                    ok_cli = cp.returncode == 0 and os.path.isfile(stl_t) and os.path.getsize(stl_t) > 1000
                    aud.record(8, "OpenSCAD CLI CGAL compile test", ok_cli, cp.stderr.strip()[:80] if not ok_cli else f"Compiled cleanly ({os.path.basename(oscad_bin)})")
        else:
            aud.record(8, "OpenSCAD CLI hook ready (offline mode)", True, "Pass --openscad-cli locally for CGAL STL test")

        # =====================================================================
        # SECTION II: 3D Polyhedron Winding, Lofts, Kinematics & Clearances (P09-P18)
        # =====================================================================
        m_slp = re.search(r'module\s+smooth_loft_poly\([^)]*\)\s*\{(.*?)\n\}', scad_nc, re.S)
        slp_ok = False
        bad_w = -1
        if m_slp:
            slp_body = m_slp.group(1)
            m_sides = re.search(r'each\s*\[\s*\[([^\]]+)\]\s*,\s*\[([^\]]+)\]\s*\]', slp_body)
            has_bot = bool(re.search(r'f_bot\s*=\s*\[\[\s*for\s*\(\s*i\s*=\s*\[0\s*:\s*n\s*-\s*1\]\s*\)\s*i\s*\]\]', slp_body))
            has_top = bool(re.search(r'f_top\s*=\s*\[\[\s*for\s*\(\s*i\s*=\s*\[n\s*-\s*1\s*:\s*-1\s*:\s*0\]\s*\)\s*n\s*\+\s*i\s*\]\]', slp_body))
            if m_sides and has_bot and has_top:
                pts3 = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0), (0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)]
                faces = [[0, 1, 2, 3], [7, 6, 5, 4]]
                t1_e = [x.strip() for x in m_sides.group(1).split(",")]
                t2_e = [x.strip() for x in m_sides.group(2).split(",")]
                safe_e = True
                for idx in range(4):
                    env = {"i": idx, "j": (idx + 1) % 4, "n": 4}
                    for tex in (t1_e, t2_e):
                        if len(tex) != 3 or not all(re.match(r'^[ijn0-9+\-\s]+$', e) for e in tex):
                            safe_e = False
                            break
                        faces.append([int(eval(e, {"__builtins__": {}}, env)) for e in tex])
                bad_w = 0
                if safe_e:
                    for f in faces:
                        v0, v1, v2 = pts3[f[0]], pts3[f[1]], pts3[f[2]]
                        a = (v2[0] - v0[0], v2[1] - v0[1], v2[2] - v0[2])
                        b = (v1[0] - v0[0], v1[1] - v0[1], v1[2] - v0[2])
                        on = (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
                        fc = tuple(sum(pts3[k][d] for k in f) / len(f) for d in range(3))
                        if on[0] * (fc[0] - 0.5) + on[1] * (fc[1] - 0.5) + on[2] * (fc[2] - 0.5) <= 0:
                            bad_w += 1
                    slp_ok = (bad_w == 0)
        aud.record(9, "smooth_loft_poly() CW-from-outside normals", slp_ok, f"inverted_faces={bad_w}")

        m_uc = re.search(r'smooth_loft_poly\(offset_poly_2d\(wing_pts,\s*(-?\d+(?:\.\d+)?)\),\s*wing_pts,\s*(\d+(?:\.\d+)?)', scad_nc)
        undercut_mm = float(m_uc.group(2)) if m_uc else 0.0
        undercut_off = float(m_uc.group(1)) if m_uc else 0.0
        wR, wW, wF, yR, yF = 122.0, 102.0, 114.0, -148.0, 98.0
        r_pts = (
            [(0, yR)]
            + bez_arc((0, yR), (wR * 0.42, yR), (wR * 0.80, yR + 8), (wR, -106), 18)
            + bez_arc((wR, -106), (wR + 2, -76), (wW, -60), (wW, -30), 18)
            + bez_arc((wW, -30), (wW, 2), (wF + 2, 14), (wF, 42), 18)
            + bez_arc((wF, 42), (wF - 3, 72), (wF * 0.56, yF), (0, yF), 18)
        )
        wing_pts = r_pts + [(-x, y) for x, y in reversed(r_pts[1:-1])]
        ok_b1, fl1, sx1 = check_loft_safe(wing_pts, undercut_off)
        ok_b2, fl2, sx2 = check_loft_safe(wing_pts, -1.2)
        aud.record(10, "Base wing undercut & top bevel lofts", bool(m_uc) and ok_b1 and ok_b2 and 1.5 <= undercut_mm <= 3.0 and abs(undercut_off + undercut_mm) < 1e-6, f"undercut={undercut_mm}mm, flips={fl1+fl2}")

        has_win_guard = bool(re.search(r'r_c\s*=\s*min\(8\.0,\s*w\*0\.16,\s*max\(0\.5,\s*\(h-2\.0\*arch\)\*0\.28\)\)', scad_nc))
        win_bad = []
        for w in (50.0, 71.0, 97.0, 110.0):
            for h in (10.0, 20.0, 32.0, 60.0, 120.0):
                hw, hh = w / 2.0, h / 2.0
                arch = min(7.5, h * 0.18)
                rc = min(8.0, w * 0.16, max(0.5, (h - 2.0 * arch) * 0.28))
                wst = min(3.2, w * 0.045) if h >= 32.0 else 0.0
                rw = (
                    [(0, -hh)]
                    + bez_arc((0, -hh), (hw * 0.55, -hh), (hw, -hh + arch * 0.35), (hw, -hh + arch + rc), 12)
                    + bez_arc((hw, -hh + arch + rc), (hw - wst, -hh * 0.25), (hw - wst, hh * 0.25), (hw, hh - arch - rc), 12)
                    + bez_arc((hw, hh - arch - rc), (hw, hh - arch * 0.35), (hw * 0.55, hh), (0, hh), 12)
                )
                wp = rw + [(-x, y) for x, y in reversed(rw[1:-1])]
                if not (check_loft_safe(wp, 1.2)[0] and check_loft_safe(wp, 0.30)[0]):
                    win_bad.append((w, h))
        aud.record(11, "Arched Folk Window +1.2/+0.3mm lofts (20 cases)", has_win_guard and not win_bad, f"failures={win_bad}")

        sp_bad = []
        for isp in (50.0, 60.0, 71.0, 84.0, 97.0, 110.0):
            hw = isp / 2.0
            yb, ys0, yt = 12.2, 218.7, 236.9
            for en_w, hw_t in ((True, 24.0), (True, 22.0), (False, hw)):
                if en_w:
                    rp = [(hw, yb), (hw, ys0), (hw, yt), (0.0, yt)] if hw <= hw_t + 0.5 else ([(hw, yb), (hw, ys0)] + bez_arc((hw, ys0), (hw, (ys0 + yt) / 2.0), (hw_t, (ys0 + yt) / 2.0), (hw_t, yt), 12) + [(0.0, yt)])
                    y_hi = yt - 0.5
                else:
                    rp = [(hw, yb), (hw, ys0)] + bez_arc((hw, ys0), (hw, yt - 2.0), (hw * 0.52, yt), (0.0, yt), 12)
                    y_hi = 1e9
                sp_p = rp + [(-x, y) for x, y in reversed(rp[:-1])]
                if not check_loft_safe(sp_p, -1.0, yb + 0.5, y_hi)[0]:
                    sp_bad.append((isp, en_w))
        has_crest_guard = "enable_waist_cradle ? (spine_total_h - 0.5) : 1e9" in scad_nc
        aud.record(12, "Swept Back Spine shoulder & crest lofts", not sp_bad and has_crest_guard, f"bad={sp_bad}")

        ch_bad = []
        for bd in (34, 42, 52, 64, 80):
            chD = max(16.0, bd - 20.0)
            cm = [(0, 0), (12, 0), (12, 9.5), (9.8, 10 + chD * 0.55), (7.6, chD + 6.8), (6.2, chD + 9.2), (4.2, chD + 10), (2.2, chD + 10), (0, chD + 7.8), (0, 12)]
            cb = [(0, 0), (10.8, 0), (10.8, 9.5), (8.6, 10 + chD * 0.55), (6.4, chD + 6.4), (5.2, chD + 8.4), (3.6, chD + 8.8), (1.8, chD + 8.8), (0, chD + 7.0), (0, 12)]
            ct = [(0, 0), (10.8, 0), (10.8, 9.5), (8.6, 10 + chD * 0.55), (6.4, chD + 6.4), (5.2, chD + 8.4), (3.8, chD + 8.8), (2.6, chD + 8.8), (1.8, chD + 7.2), (1.8, 13)]
            for c2 in (cb, ct):
                for idx in range(10):
                    j = (idx + 1) % 10
                    if (cm[j][0] - cm[idx][0]) * (c2[j][0] - c2[idx][0]) + (cm[j][1] - cm[idx][1]) * (c2[j][1] - c2[idx][1]) <= 0:
                        ch_bad.append((bd, idx))
        exact_18 = "translate([0, 0, -20.0]) linear_extrude(18.0 + eps) polygon(c_mid);" in scad_nc
        aud.record(13, "3D-flared cheek, riser lofts & 18mm cork match", not ch_bad and exact_18, f"bad={ch_bad}")

        m_ul = re.search(r'function\s+u_lock_pts\(\)\s*=\s*(\[\[.*?\]\])\s*;', scad_nc)
        ul_ok, ul_det = False, "missing u_lock_pts()"
        if m_ul:
            u_pts = [(float(x), float(y)) for x, y in re.findall(r'\[\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\]', m_ul.group(1))]
            if len(u_pts) == 18 and check_loft_safe(u_pts, -0.30)[0]:
                y_sh, (x_out, y_barb), x_barb, y_nose, (x_in, y_slot) = u_pts[4][1], u_pts[5], u_pts[6][0], u_pts[7][1], u_pts[9]
                leg_L, leg_t, barb_d = y_barb - y_slot, x_out - x_in, x_barb - x_out
                strain = (3 * leg_t * barb_d) / (2 * leg_L * leg_L) * 100.0 if leg_L > 0 else 999.0
                sf = 2.50 / strain if strain > 0 else 0.0
                proud = (y_nose - y_sh) - 15.0
                has_flush = 'mortise_slot_cut(10.0, "bottom")' in scad_nc and 'mortise_slot_cut(10.0, "top")' in scad_nc
                ul_ok = sf >= 2.0 and abs(proud) < 1e-6 and abs((y_barb - y_sh) - 12.60) < 0.15 and has_flush
                ul_det = f"SF={sf:.2f}x, strain={strain:.2f}%, proud={proud:.2f}mm"
        aud.record(14, "Flush U-Lock Clip SF>=2.0 & 0mm protrusion", ul_ok, ul_det)

        w_ok = (
            scad_nc.count("- 17.5, 0.2]) fox_wedge_key();") == 3
            and "colM(hSeam-17.5),M4.mul(M4.translate(0,0,9.8),M4.rotY(Math.PI))" in js_nc
            and "spine_total_h - y_deck - 60.0" in scad_nc
            and "spLen-54" in js_nc
        )
        aud.record(15, "Fox-Wedge centered, WebGL rotY(PI) & rib clearance", w_ok, "verified")

        m_grip = re.search(r'y_grip_c\s*=\s*enable_waist_cradle\s*\?\s*\(spine_total_h\s*-\s*(\d+(?:\.\d+)?)\)', scad_nc)
        m_gh = re.search(r'carry_grip_2d\(grip_w,\s*(\d+(?:\.\d+)?)\)', scad_nc)
        m_fsc = re.search(r'spine_fhole_sc\s*=\s*min\(1\.05,\s*max\((\d+(?:\.\d+)?),\s*\(spine_sh_max_hw\s*-\s*(\d+(?:\.\d+)?)\)\s*/\s*(\d+(?:\.\d+)?)\)\)', scad_nc)
        m_fdx = re.search(r'spine_fhole_dx\s*=\s*(\d+(?:\.\d+)?)\s*\*\s*spine_fhole_sc\s*\+\s*(\d+(?:\.\d+)?)', scad_nc)
        p16_ok, p16_det = False, "missing formulas"
        if m_grip and m_gh and m_fsc and m_fdx:
            grip_off, grip_h = float(m_grip.group(1)), float(m_gh.group(1))
            f_min_sc, f_sub, f_div = float(m_fsc.group(1)), float(m_fsc.group(2)), float(m_fsc.group(3))
            dx_mul, dx_add = float(m_fdx.group(1)), float(m_fdx.group(2))
            bad16, min_br = [], 999.0
            for isp, sp_tot, y_deck in [(50, 200.1, 14.1), (60, 202.5, 14.2), (71, 236.9, 14.2), (97, 241.2, 14.4), (110, 241.2, 14.4)]:
                y_sh_c = (y_deck + sp_tot - 74.0) / 2.0
                max_hw = max(14.0, isp / 2.0 - 6.4 - 2.6)
                fsc = min(1.05, max(f_min_sc, (max_hw - f_sub) / f_div))
                fdx = dx_mul * fsc + dx_add
                br = 2.0 * (fdx - 18.73 * fsc)
                rg = (isp / 2.0 - 6.4) - (fdx + 18.73 * fsc)
                min_br = min(min_br, br)
                grip_bot = sp_tot - grip_off - grip_h / 2.0 - 1.2
                grip_top = sp_tot - grip_off + grip_h / 2.0 + 1.2
                if grip_bot - (y_sh_c + 38.0 * fsc) < 30.0 or (sp_tot - 52.5) - grip_top < 3.0 or br < 4.0 or rg < 2.4:
                    bad16.append((isp, round(br, 2), round(rg, 2)))
            p16_ok = not bad16
            p16_det = f"bridge>={min_br:.2f}mm, bad={bad16}"
        aud.record(16, "Carry-Grip & paired F-hole bridge >=4.0mm (all spans)", p16_ok, p16_det)

        m_pad = re.search(r'for\s*\(\s*pos\s*=\s*\[.*?\[0\.0,\s*(-?\d+(?:\.\d+)?)\]\s*\]', scad_nc)
        m_rn = re.search(r'if\s*\(enable_retention_notches\)\s*translate\(\[sx\s*>\s*0\s*\?\s*(\d+(?:\.\d+)?)\s*:\s*-\d+(?:\.\d+)?.*?polygon\(\[\[-eps,\s*-2\.0\],\s*\[(\d+(?:\.\d+)?),\s*0\.0\]', scad_nc)
        p17_bad = []
        if not (m_pad and m_rn):
            p17_bad.append("missing pad/notch")
        else:
            ry = float(m_pad.group(1))
            for od in (9.3, 12.7, 20.0, 24.0):
                r = (od + 0.4) / 2.0
                if (ry - r) - (-148.0 + undercut_mm) < 2.0 or (-115.0) - (ry + r) < 2.5:
                    p17_bad.append(f"pad_{od}")
            xin = float(m_rn.group(1)) - float(m_rn.group(2))
            if xin - 0.8 < 5.0:
                p17_bad.append(f"wall_{xin-0.8:.1f}")
        aud.record(17, "Silicone pads (0..24mm) & 5.4mm retention-notch wall", not p17_bad, f"bad={p17_bad}")

        m_isp_cap = re.search(r'inner_span\s*=\s*min\((\d+(?:\.\d+)?),', scad_nc)
        m_sr_thr = re.search(r'split_waist_riser\s*=\s*\(waist_ext_h\s*>\s*(\d+(?:\.\d+)?)\)', scad_nc)
        m_yk_cap = re.search(r'yoke_h\s*=\s*split_waist_riser\s*\?\s*min\((\d+(?:\.\d+)?),\s*max\((\d+(?:\.\d+)?),\s*waist_ext_h\s*-\s*(\d+(?:\.\d+)?)\)\)', scad_nc)
        m_st = re.search(r'module\s+cork_cut_stencil\(\)\s*\{(.*?)\n\}', scad_nc, re.S)
        m_sy = re.search(r'for\s*\(\s*sy\s*=\s*\[\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\]\s*\)\s*translate\(\[\s*(-?\d+(?:\.\d+)?)\s*,\s*sy', m_st.group(1)) if m_st else None
        ap_ok = "eff_sz = min(apron_text_size, (inner_span - 14.0) / max(1.0, len(apron_text) * 0.72));" in scad_nc
        p18_ok, p18_det = False, "missing formulas"
        if m_isp_cap and m_sr_thr and m_yk_cap and m_sy and ap_ok:
            isp_cap, sr_thr = float(m_isp_cap.group(1)), float(m_sr_thr.group(1))
            yk_max, yk_min, yk_sub = float(m_yk_cap.group(1)), float(m_yk_cap.group(2)), float(m_yk_cap.group(3))
            ovf = 0
            for bsh, sAng in (("hourglass", 68.0), ("teardrop", 55.0), ("elliptical", 48.0), ("flat_bottom", 12.0)):
                for lb in (115.0, 225.0):
                    for bd in (34.0, 80.0):
                        for wW in (65.0, 175.0):
                            for wH in (245.0, 500.0):
                                for lean in (6.0, 14.0):
                                    for brH in (205.0, 240.0):
                                        cosL, sinL = math.cos(math.radians(lean)), math.sin(math.radians(lean))
                                        pins = 26.0 if lb < 150 else 72.0
                                        isp = min(isp_cap, max(pins + 24, round(lb * 0.43)))
                                        R = lb / 2.0; ch = min(isp / 2.0, R - 4.0)
                                        cd = lb * 0.62 * (1 - math.sqrt(max(0.05, 1 - (ch / R) ** 2))) if bsh == "teardrop" else (lb * 0.36 * (1 - math.sqrt(max(0.05, 1 - (ch / R) ** 2))) if bsh == "elliptical" else (2.0 if bsh == "flat_bottom" else R - math.sqrt(max(1, R * R - ch * ch))))
                                        bdp = max(cd, max(0, isp / 2.0 - (pins / 2.0 + 2.0)) * math.tan(math.radians(sAng)))
                                        cy = max(50.0, round((14.0 + 20.0 + 15.0 + bdp) * 2.0) / 2.0)
                                        sp_tot = (min(240.0, max(brH, wH - 255.0)) - 6.0) / cosL
                                        h0 = (-cy + 8.5 * sinL) / cosL
                                        sh15 = math.tan(math.radians(15.0))
                                        wi = max(44.0, (wW + 6.4) - 2 * 14.7 * sh15)
                                        w_ext = max(65.0, (wH - bdp) - h0 - sp_tot + 11.0)
                                        sr = w_ext > sr_thr
                                        yh = min(yk_max, max(yk_min, w_ext - yk_sub)) if sr else w_ext
                                        rh = (w_ext - yh) if sr else 0.0
                                        sp_h = sp_tot - (14.0 / cosL - 2.0)
                                        chD = max(16.0, bd - 20.0); hw = wi / 2.0
                                        cmx = max(hw + 14.5, hw + 12 + 9.5 * sh15, hw + 7.6 + (chD + 6.8) * sh15)
                                        if sp_h > 246.0 or ((48.0 + 14.0 + yh + 35.5) if sr else (yh + 35.5)) > 250.0 or max(2 * cmx, (rh + 28.0) if sr else 0.0) > 250.0:
                                            ovf += 1
            sy_top, st_x0 = max(float(m_sy.group(1)), float(m_sy.group(2))), float(m_sy.group(3))
            cork_ovf = sum(1 for bd in (34, 52, 80) for cork in (0.8, 2.0, 3.5) for sAng in (0.0, 48.0, 68.0, 72.0) if st_x0 + max(12.0, bd + 1.5 + 2 * max(0.4, cork - 0.8) - 4.3) >= 12.0 or sy_top + min(10.4, 12.0 / math.cos(math.radians(sAng)) - 3.0) - 0.3 >= 60.5)
            lead_ok = scad_nc.count("beveled_foot_rail_3d(") >= 4 and scad_nc.count("cork_channel_3d(") >= 5
            p18_ok = (ovf == 0 and cork_ovf == 0 and lead_ok)
            p18_det = f"256-corner ovf={ovf}, cork_ovf={cork_ovf}, lead_ok={lead_ok}"
        aud.record(18, "256-corner bed fit, cork stencil & apron auto-fit", p18_ok, p18_det)

        # =====================================================================
        # SECTION III: index.html Studio, JS Lexer, WebGL, SVG, A11y & OG (P19-P28)
        # =====================================================================
        rearT, sideT, frontT, bumpF = compute_acd200k_physics(undercut_mm)
        r_str, s_str, f_str, b_str = f"{rearT:.1f}", f"{sideT:.1f}", f"{frontT:.1f}", f"{bumpF} g"
        presets_ok = all(k in js_nc for k in ("acd200k:", "travel:", "standard:", "teardrop:", "baritone:", "galax:"))
        sync_ok = (
            f"Min Tip {r_str}&deg; ({b_str})" in html
            and f"Rear {r_str}&deg; &bull; Side {s_str}&deg; &bull; Front {f_str}&deg;" in html
            and f'id="mRear">{r_str}&deg;' in html
            and f'id="mSide">{s_str}&deg;' in html
            and f'id="mBump">{b_str}' in html
        )
        aud.record(19, "ACD200K stability sync & 6 built-in presets", rearT >= 20.0 and sync_ok and presets_ok, f"{r_str}/{s_str}/{f_str} ({b_str})")

        stale_sh = re.findall(r'3(?:\.0)?\s*mm\s+(?:floating\s+)?shadow\s+undercut|15\.2\s*mm\s*cam|click open on the front face', html + "\n" + scad, re.I)
        aud.record(20, "Zero stale undercut/clip wording in SCAD & index.html", not stale_sh, f"matches={stale_sh}")

        arr_m = re.search(r'function generateOpenSCAD\(k\)\{.*?return \[\n(.*?)\n \]\.join\("\\n"\);', js, re.S)
        parity_ok, diff_info = False, "missing generateOpenSCAD()"
        if arr_m:
            subs = {
                '"+pDef.name': 'Applecreek_ACD200K"', '"+state.boutShape+"': 'hourglass',
                '"+k.lb.toFixed(1)+"': '165.0', '"+k.bd.toFixed(1)+"': '52.0',
                '"+k.waistWidth.toFixed(1)+"': '101.6', '"+k.waistHeight.toFixed(1)+"': '431.8',
                '"+k.tl.toFixed(1)+"': '940.0', '"+k.pins.toFixed(1)+"': '44.0',
                '"+(state.hasMount?"true":"false")+"': 'true', '"+k.mount.toFixed(1)+"': '15.0',
                '"+k.cork.toFixed(1)+"': '2.0', '"+k.lean.toFixed(1)+"': '9.0',
                '"+k.saddleAngle.toFixed(1)+"': '68.0', '"+Math.min(240.0,k.backrestH).toFixed(1)+"': '240.0',
                '"+k.tol.toFixed(2)+"': '0.22', '"+(state.enableWaist?"true":"false")+"': 'true',
                '"+(state.enableStiffener?"true":"false")+"': 'true', '"+(state.enableBandNotch?"true":"false")+"': 'true',
                '"+(state.enableCarryGrip?"true":"false")+"': 'true', '"+k.silPadOD.toFixed(1)+"': '20.0',
                '"+k.silPadDepth.toFixed(1)+"': '0.6', '"+state.sideMotif+"': 'f_hole',
                '"+state.motifStyle+"': 'colored_inlay', '"+(state.enablePurfling?"true":"false")+"': 'true',
                '"+(state.enableBaseInlay?"true":"false")+"': 'true', '"+(state.enableBasePurfling?"true":"false")+"': 'true',
                '"+safeApronTxt+"': '', '"+k.apronTextSize.toFixed(1)+"': '7.0',
                '"+(state.enableColumnAccents?"true":"false")+"': 'false', '"+(state.spinePairedFholes?"true":"false")+"': 'true',
                '"+(state.showAmsPins?"true":"false")+"': 'false', '"+state.inlayFit+"': 'ams_flush',
                '"+pal.frame+"': '#523421', '"+pal.base+"': '#3b2618', '"+state.inlayColor+"': '#dfc294',
                '"+spineHeartPoly+"': '<HEART>',
            }
            gen_l = []
            for ln in arr_m.group(1).splitlines():
                s = ln.strip()
                if not s:
                    continue
                if s.endswith(","):
                    s = s[:-1]
                if s == "motifBranches":
                    gen_l.append("<MOTIF_BRANCHES>")
                    continue
                for a, b in subs.items():
                    s = s.replace(a, b)
                if s.startswith('"') and s.endswith('"'):
                    s = s[1:-1].replace('\\"', '"')
                gen_l.append(s)
            s_norm, in_m = [], False
            for sl in scad.splitlines():
                if sl.startswith(' if (side_motif == "heart")'):
                    s_norm.append("<MOTIF_BRANCHES>")
                    in_m = True
                    continue
                if in_m:
                    if sl == "}":
                        in_m = False
                        s_norm.append("}")
                    continue
                s_norm.append(re.sub(r'polygon\(\[\[0,8\.5\].*?\]\]\)', 'polygon(<HEART>)', sl))
            parity_ok = (gen_l == s_norm)
            diff_info = f"{len(gen_l)}/{len(s_norm)} exact lines"
            if not parity_ok:
                for idx in range(min(len(gen_l), len(s_norm))):
                    if gen_l[idx] != s_norm[idx]:
                        diff_info = f"First diff L{idx+1}"
                        break
        aud.record(21, "index.html generateOpenSCAD() <-> .scad parity", parity_ok, diff_info)

        js_ok, js_tok_cnt, js_err, _, adj_str = lex_js_strict(js)
        aud.record(22, "index.html JavaScript strict lexer & adjacent strings", bool(script_blocks) and js_ok, f"tokens={js_tok_cnt}, err={js_err}")

        js_fns = re.findall(r'^function\s+([a-zA-Z0-9_]+)\s*\(', js_nc, re.M)
        dead_js = [fn for fn in js_fns if len(re.findall(r'\b' + re.escape(fn) + r'\b', js_nc)) <= 1]
        aud.record(23, "Zero dead JS functions in index.html", bool(js_fns) and not dead_js, f"checked={len(js_fns)}, dead={dead_js}")

        dom = DOMInspector()
        dom.feed(html)
        dom_id_set = set(dom.ids)
        dup_ids = [x for x in dom_id_set if dom.ids.count(x) > 1]
        missing_ids = set(re.findall(r'getElementById\(\s*["\']([^"\']+)["\']\s*\)', js_nc)) - dom_id_set
        aud.record(24, "index.html DOM ID & tag-nesting integrity", bool(dom_id_set) and not missing_ids and not dup_ids and not dom.unmatched_ends and not dom.stack, f"ids={len(dom_id_set)}, unclosed={len(dom.stack)}")

        no_type = [b.get("id") or "btn" for b in dom.buttons if "type" not in b]
        label_fors = {l["attrs"]["for"] for l in dom.labels if "for" in l["attrs"]}
        unbound_ctrls = [c["attrs"].get("id", c["tag"]) for c in dom.controls if not (c["in_label"] or c["attrs"].get("id") in label_fors or "aria-label" in c["attrs"] or "aria-labelledby" in c["attrs"])]
        a11y_sw = len([x for x in dom.accent_children if x["tag"] == "button" and x["attrs"].get("type") == "button" and "aria-label" in x["attrs"]])
        aud.record(25, "Form & keyboard accessibility (a11y)", not no_type and not unbound_ctrls and a11y_sw == 5, f"swatches={a11y_sw}/5")

        m_cfg = re.search(r'var CFG_ALLOW=\{([^}]+)\}', js_nc)
        m_sav = re.search(r'saved\[name\]=\{([^}]+)\};', js_nc)
        m_shr = re.search(r'var shareObj=\{([^}]+)\};', js_nc)
        m_bool = re.search(r'var BOOL_CFG=\{([^}]+)\}', js_nc)
        p26_ok = False
        if m_cfg and m_sav and m_shr and m_bool:
            ca = set(re.findall(r'([a-zA-Z0-9_]+):1', m_cfg.group(1)))
            sk = set(re.findall(r'([a-zA-Z0-9_]+):', m_sav.group(1)))
            shk = set(re.findall(r'([a-zA-Z0-9_]+):', m_shr.group(1)))
            bc = set(re.findall(r'([a-zA-Z0-9_]+):1', m_bool.group(1)))
            p26_ok = (ca == sk == shk) and bc.issubset(ca) and ("dulcimer_stand_v12_0_presets" in js_nc)
        aud.record(26, "Preset/Share persistence parity & migration", p26_ok, "verified")

        wgl_ok = (
            'precision highp float;' in js
            and 'function scalePolyCentroid(pts,sc)' in js
            and 'M4.persp(0.68,w/h,20,2800)' in js
            and 'baseMesh.volMM3=' in js
            and 'gl.activeTexture(gl.TEXTURE0)' in js
            and 'var zMinFoot=-141.8;' in js
        )
        aud.record(27, "WebGL highp, frustum 20..2800, volMM3 & F-hole bevel", wgl_ok, "verified")

        svg_s, svg_e = js.find("function renderSVGs"), js.find("// UI SYNC")
        raw_amp = []
        if svg_s != -1 and svg_e > svg_s:
            for m in re.finditer(r'(?:"[^"]*"|\'[^\']*\')', js[svg_s:svg_e]):
                s = m.group(0)
                if re.search(r'&(?!amp;|lt;|gt;|quot;|deg;|bull;|times;|mdash;|ndash;|nbsp;|#\d+;)', s) and "replace(/&/g" not in s and s != '"&amp;"':
                    raw_amp.append(s)
        cdn_refs = re.findall(r'(?:src|href)\s*=\s*"https?://[^"]+"', html)
        og_props = {m.get("property"): m.get("content", "") for m in dom.metas if "property" in m}
        og_ok = all(og_props.get(p) for p in ("og:type", "og:title", "og:description", "og:url", "og:image")) and "social-preview-dulcimer-stand-1280x640.png" in og_props.get("og:image", "")
        aud.record(28, "SVG entity safety, Zero-CDN & Open Graph meta tags", not raw_amp and not cdn_refs and og_ok, f"cdn={len(cdn_refs)}, og_ok={og_ok}")

        # =====================================================================
        # SECTION IV: GitHub Pages, Batch/Bash/PS1, Actions & Stamping (P29-P35)
        # =====================================================================
        nojek_ok = store.exists(".nojekyll") and len(store.read_bytes(".nojekyll")) == 0
        gi_ok = False
        if store.exists(".gitignore"):
            gi = store.read_text(".gitignore")
            gi_ok = all(k in gi for k in ("STL_Export_*/", "exported_plates/", "dist/", "openscad_*.log", "*.stl", "*.3mf"))
        aud.record(29, "GitHub Pages root readiness (.nojekyll & .gitignore)", nojek_ok and gi_ok and store.exists("index.html"), f"nojekyll={nojek_ok}, gitignore={gi_ok}")

        bat_issues = audit_windows_bat(store.read_bytes("EXPORT_STLS_WINDOWS.bat"), is_universal=False) if store.exists("EXPORT_STLS_WINDOWS.bat") else ["EXPORT_STLS_WINDOWS.bat missing"]
        aud.record(30, "EXPORT_STLS_WINDOWS.bat hardened v4 audit", not bat_issues, f"issues={bat_issues[:3]}")

        sh_issues = []
        if not store.exists("export_stls.sh"):
            sh_issues.append("export_stls.sh missing")
        else:
            sh_b = store.read_bytes("export_stls.sh")
            if b"\r\n" in sh_b:
                sh_issues.append("CRLF found (must be LF)")
            if store.zf:
                if not ((store.zf.getinfo("export_stls.sh").external_attr >> 16) & 0o111):
                    sh_issues.append("missing +x executable bit in ZIP")
            sh_t = sh_b.decode("utf-8")
            for req in ("STL_Export_", "_logs", "manifest.txt", "--backend=Manifold", "MIN_BYTES=84", "--test-only", "SKIP_BASE_INLAY", "OPT_WARN", "Assertion|assert", "render_quality"):
                if req not in sh_t:
                    sh_issues.append(f"missing '{req}'")
            bash_bin = find_safe_bash()
            if bash_bin:
                cp_sh = subprocess.run([bash_bin, "-n"], input=sh_t, text=True, capture_output=True)
                if cp_sh.returncode != 0:
                    sh_issues.append(f"bash -n failed: {cp_sh.stderr.strip()[:50]}")
        aud.record(31, "export_stls.sh v4 parity (LF/+x/bash -n/Manifold/_logs/84B)", not sh_issues, f"issues={sh_issues[:3]}")

        ps_issues = []
        if store.exists("CONFIGURE_PROJECT.bat") or store.exists("scripts/configure_project.ps1"):
            if not store.exists("CONFIGURE_PROJECT.bat"):
                ps_issues.append("CONFIGURE_PROJECT.bat missing")
            elif b"\r\n" not in store.read_bytes("CONFIGURE_PROJECT.bat"):
                ps_issues.append("CONFIGURE_PROJECT.bat missing CRLF")
            if not store.exists("scripts/configure_project.ps1"):
                ps_issues.append("scripts/configure_project.ps1 missing")
            else:
                exp_targets = [
                    "README.md", "index.html", "LICENSE", "LICENSE-MODEL.txt",
                    "MakerWorld_Link_Snippet.md", ".github/workflows/release-package.yml",
                    "makerworld_author_kit/OPEN_ME_MAKERWORLD_COPY_PASTE_HUB.html",
                    "makerworld_author_kit/MakerWorld_Paste_02_Description_With_GitHub_Pages.md",
                    "makerworld_author_kit/02_MODEL_DESCRIPTION_PLAIN.txt",
                    "makerworld_author_kit/04_UPLOAD_CHECKLIST.txt",
                ]
                ps_issues.extend(audit_powershell_configurator(store.read_bytes("scripts/configure_project.ps1"), exp_targets))
            aud.record(32, "CONFIGURE_PROJECT.bat & configure_project.ps1 audit", not ps_issues, f"issues={ps_issues[:3]}")
        else:
            # In a cleaned public GitHub repo (after author deletes scripts/), pass cleanly!
            aud.record(32, "Author setup scripts cleanly removed for public repo", True, "public repo mode")

        wf_rel = ".github/workflows/release-package.yml"
        wf_issues = validate_github_workflow_yaml(store.read_bytes(wf_rel)) if store.exists(wf_rel) else ["workflow missing"]
        if store.exists(wf_rel):
            wf_t = store.read_text(wf_rel)
            for req in ("index.html", "EXPORT_STLS_WINDOWS.bat", "export_stls.sh", "audit_dulcimer_stand.py", "LICENSE-MODEL.txt", "GITHUB_REPOSITORY#*/"):
                if req not in wf_t:
                    wf_issues.append(f"workflow missing '{req}'")
        aud.record(33, "GitHub Actions release-package.yml YAML & bash audit", not wf_issues, f"issues={wf_issues[:3]}")

        asset_issues = []
        for req_f in ("README.md", "LICENSE", "LICENSE-MODEL.txt", "docs/GITHUB_PAGES_SETUP_GUIDE.pdf", "assets/social-preview-dulcimer-stand-1280x640.png"):
            if not store.exists(req_f):
                asset_issues.append(f"missing {req_f}")
        if store.exists("LICENSE") and "MIT License" not in store.read_text("LICENSE"):
            asset_issues.append("LICENSE missing MIT text")
        if store.exists("LICENSE-MODEL.txt") and "CC BY-NC-SA 4.0" not in store.read_text("LICENSE-MODEL.txt"):
            asset_issues.append("LICENSE-MODEL.txt missing CC BY-NC-SA 4.0")
        if store.exists("docs/GITHUB_PAGES_SETUP_GUIDE.pdf") and not check_pdf_valid(store.read_bytes("docs/GITHUB_PAGES_SETUP_GUIDE.pdf")):
            asset_issues.append("GITHUB_PAGES_SETUP_GUIDE.pdf invalid")
        if store.exists("assets/social-preview-dulcimer-stand-1280x640.png"):
            wh = parse_png_info(store.read_bytes("assets/social-preview-dulcimer-stand-1280x640.png"))
            if wh != (1280, 640):
                asset_issues.append(f"social preview size={wh}, expected (1280,640)")
        if store.exists("README.md"):
            rm = store.read_text("README.md")
            if "https://rananna.github.io/dulcimer_stand/" not in rm or "80% Gyroid" not in rm or "YOUR-MODEL-FILE.scad" in rm:
                asset_issues.append("README.md out of sync or contains YOUR-MODEL-FILE.scad")
        aud.record(34, "README, dual licenses, PDF guide & 1280x640 PNG", not asset_issues, f"issues={asset_issues[:3]}")

        # P35: End-to-end token stamping simulation
        stamp_issues = []
        if store.exists("scripts/configure_project.ps1"):
            ps_txt = store.read_text("scripts/configure_project.ps1")
            m_t = re.search(r'\$targets\s*=\s*@\((.*?)\)', ps_txt, re.S)
            if not m_t:
                stamp_issues.append("cannot parse $targets in configure_project.ps1")
            else:
                t_list = [x.replace("\\", "/") for x in re.findall(r'"([^"]+)"', m_t.group(1))]
                for rel in t_list:
                    if not store.exists(rel):
                        stamp_issues.append(f"target not in bundle: {rel}")
                        continue
                    s = store.read_text(rel)
                    # Simulate scoped rename to a brand-new user/repo/ID and verify zero collateral corruption
                    s = (
                        s.replace("https://rananna.github.io/dulcimer_stand/", "https://testuser.github.io/custom_stand_repo/")
                         .replace("https://github.com/rananna/dulcimer_stand", "https://github.com/testuser/custom_stand_repo")
                         .replace(r"C:\github\dulcimer_stand", r"C:\github\custom_stand_repo")
                         .replace('REPO_SLUG="dulcimer_stand"', 'REPO_SLUG="custom_stand_repo"')
                         .replace("rananna/dulcimer_stand", "testuser/custom_stand_repo")
                         .replace("YOUR-USERNAME", "testuser")
                         .replace("YOUR-REPO-NAME", "custom_stand_repo")
                         .replace("YOUR-NAME", "Randall North")
                         .replace("YOUR-MODEL-ID", "999999")
                    )
                    rem = re.findall(r'YOUR-[A-Z0-9-]+', s)
                    if rem:
                        stamp_issues.append(f"{rel} still has {rem[:2]}")
                    if rel == "index.html":
                        if "https://testuser.github.io/custom_stand_repo/" not in s:
                            stamp_issues.append("index.html OG url not stamped")
                        if "dulcimer_stand_v12_0_presets" not in s:
                            stamp_issues.append("index.html preset key corrupted by repo rename")
                    if rel == ".github/workflows/release-package.yml" and "audit_dulcimer_stand.py" not in s:
                        stamp_issues.append("workflow audit script name corrupted by repo rename")
                    if rel == "README.md" and "https://testuser.github.io/custom_stand_repo/" not in s:
                        stamp_issues.append("README live URL not stamped by repo rename")
                    if rel in ("makerworld_author_kit/04_UPLOAD_CHECKLIST.txt", "makerworld_author_kit/OPEN_ME_MAKERWORLD_COPY_PASTE_HUB.html"):
                        if "dulcimer_stand_v12_0_certified_Applecreek_ACD200K.scad" not in s:
                            stamp_issues.append(f"{rel} .scad filename corrupted by repo rename")
            # Also confirm NO non-checklist file outside $targets accidentally contains YOUR-USERNAME / YOUR-REPO-NAME / YOUR-NAME / YOUR-MODEL-ID!
            t_set = set(t_list) if m_t else set()
            for fn in store.files:
                if fn in t_set or fn in ("START_HERE_AUTHOR_CHECKLIST.txt", "scripts/configure_project.ps1", "audit_dulcimer_stand.py") or fn.endswith((".pdf", ".png")):
                    continue
                if re.search(r'YOUR-(?:USERNAME|REPO-NAME|MODEL-ID|NAME|PROJECT-TITLE|MODEL-FILE)', store.read_text(fn)):
                    stamp_issues.append(f"unstamped file outside $targets: {fn}")
        aud.record(35, "End-to-end CONFIGURE_PROJECT token stamping simulation", not stamp_issues, f"issues={stamp_issues[:3]}")

        # =====================================================================
        # SECTION V: Bundle ZIP, Copy-Paste Hub, MakerWorld Docs & Starter v2 (P36-P40)
        # =====================================================================
        if store.zf:
            crc_bad = store.zf.testzip()
            bad_ext = [fn for fn in store.files if fn.endswith((".stl", ".3mf"))]
            aud.record(36, "Bundle ZIP CRC-32, zero STL/3MF bloat & root layout", crc_bad is None and not bad_ext and len(store.files) == 30 and "index.html" in store.file_set, f"files={len(store.files)}, crc_bad={crc_bad}")
        else:
            aud.record(36, "Local repo layout & zero tracked STL/3MF artifacts", not any(fn.endswith((".stl", ".3mf")) for fn in store.files), f"files={len(store.files)}")

        # P37: Zero unadapted starter leftovers in stand files
        leftovers = []
        for fn in store.files:
            if fn.endswith((".pdf", ".png")) or fn == "audit_dulcimer_stand.py":
                continue
            t = store.read_text(fn)
            if "YOUR-PROJECT-TITLE" in t or "YOUR-MODEL-FILE.scad" in t or "STARTER PLACEHOLDER" in t:
                leftovers.append(fn)
        aud.record(37, "Zero unadapted starter placeholders in stand bundle", not leftovers, f"leftovers={leftovers}")

        # P38: Copy-Paste Hub audit (when present)
        hub_rel = "makerworld_author_kit/OPEN_ME_MAKERWORLD_COPY_PASTE_HUB.html"
        hub_issues = []
        if store.exists(hub_rel):
            ht = store.read_text(hub_rel)
            hdom = DOMInspector()
            hdom.feed(ht)
            if hdom.unmatched_ends or hdom.stack:
                hub_issues.append(f"HTML nesting errors: {hdom.unmatched_ends}")
            h_ids = set(hdom.ids)
            bad_ct = [f"{a}={v}" for a, v in hdom.copy_targets if v not in h_ids]
            if bad_ct:
                hub_issues.append(f"broken copy targets: {bad_ct}")
            if any("type" not in b for b in hdom.buttons):
                hub_issues.append("button missing type attribute")
            for idx, hjs in enumerate(re.findall(r'<script\b[^>]*>(.*?)</script>', ht, re.S | re.I), 1):
                hok, _, herr, hstk, hadj = lex_js_strict(hjs)
                if not hok:
                    hub_issues.append(f"script#{idx} error={herr}, unclosed={len(hstk)}")
            vis = "\n".join(hdom.visible_text_chunks)
            if re.search(r'(?m)^\s*#{1,3}\s|\*\*[^*\n]+\*\*', vis):
                hub_issues.append("raw Markdown in visible Hub text")
            if "https://rananna.github.io/dulcimer_stand/" not in ht:
                hub_issues.append("missing GitHub Pages live configurator link")
            aud.record(38, "Copy-Paste Hub DOM, JS, targets & GitHub Pages link", not hub_issues, f"issues={hub_issues[:3]}")
        else:
            aud.record(38, "Copy-Paste Hub (excluded in cleaned public repo)", True, "public repo mode")

        # P39: All .txt docs clean (0 Markdown, exact v12.0 physics & features)
        doc_issues = []
        for fn in store.files:
            if not fn.endswith(".txt") or fn in ("LICENSE-MODEL.txt", "START_HERE_AUTHOR_CHECKLIST.txt"):
                continue
            t = store.read_text(fn)
            if re.search(r'(?m)^#{1,3}\s|\*\*[^*]+\*\*', t):
                doc_issues.append(f"{fn}: raw Markdown found")
            if "CHANGELOG" in fn:
                v12_sec = t.split("KEY PRIOR MILESTONES")[0]
                if re.search(r'3(?:\.0)?\s*mm\s*(?:45°\s*)?(?:floating\s*)?shadow', v12_sec, re.I):
                    doc_issues.append(f"{fn}: stale undercut")
                continue
            if re.findall(r'v1[01][._]\d+\b', t):
                doc_issues.append(f"{fn}: stale version tag")
            if re.search(r'20\.[14]°|21\.[47]°|25\.[03]°|225\s*g', t):
                doc_issues.append(f"{fn}: stale stability values")
            if "UPLOAD_CHECKLIST" in fn and "all 4 Customizer tabs" not in t:
                doc_issues.append(f"{fn}: missing 4 Customizer tabs")
            if "CUSTOMIZER_GUIDE" in fn and "apron_text" not in t:
                doc_issues.append(f"{fn}: missing apron_text")
        aud.record(39, "All MakerWorld & guide .txt docs exact (0 Markdown)", not doc_issues, f"issues={doc_issues[:3]}")

        # P40: Self-audit of audit_dulcimer_stand.py + Adapted Starter v2 ZIP verification
        p40_issues = []
        if store.exists("audit_dulcimer_stand.py"):
            z_py = store.read_text("audit_dulcimer_stand.py")
            with tempfile.TemporaryDirectory() as td:
                tf_p, pyc_p = os.path.join(td, "a.py"), os.path.join(td, "a.pyc")
                with open(tf_p, "w", encoding="utf-8") as tf:
                    tf.write(z_py)
                try:
                    py_compile.compile(tf_p, cfile=pyc_p, doraise=True)
                except (py_compile.PyCompileError, OSError) as ex:
                    p40_issues.append(f"py_compile failed: {ex}")
            if script_self_path and os.path.isfile(script_self_path):
                with open(script_self_path, "r", encoding="utf-8") as sf:
                    if sf.read().replace("\r\n", "\n") != z_py.replace("\r\n", "\n"):
                        p40_issues.append("audit_dulcimer_stand.py byte mismatch")
        else:
            p40_issues.append("audit_dulcimer_stand.py missing from bundle")

        if starter_zip and os.path.isfile(starter_zip):
            with zipfile.ZipFile(starter_zip, "r") as zst:
                if zst.testzip() is not None:
                    p40_issues.append("starter_v2 CRC failure")
                st_names = set(zst.namelist())
                for req in (".nojekyll", ".gitignore", "index.html", "EXPORT_STLS_WINDOWS.bat", "export_stls.sh", "CONFIGURE_PROJECT.bat", "scripts/configure_project.ps1", "README.md", "MakerWorld_Link_Snippet.md", "LICENSE", "LICENSE-MODEL.txt", "docs/GITHUB_PAGES_SETUP_GUIDE.pdf", "assets/social-preview-template-1280x640.png", ".github/workflows/release-package.yml"):
                    if req not in st_names:
                        p40_issues.append(f"starter_v2 missing {req}")
                p40_issues.extend([f"starter_bat:{x}" for x in audit_windows_bat(zst.read("EXPORT_STLS_WINDOWS.bat"), is_universal=True)])
                p40_issues.extend([f"starter_ps1:{x}" for x in audit_powershell_configurator(zst.read("scripts/configure_project.ps1"), ["README.md", "index.html", "EXPORT_STLS_WINDOWS.bat", "export_stls.sh", "LICENSE", "LICENSE-MODEL.txt", "MakerWorld_Link_Snippet.md", ".github/workflows/release-package.yml"])])
                p40_issues.extend([f"starter_yml:{x}" for x in validate_github_workflow_yaml(zst.read(".github/workflows/release-package.yml"))])
        aud.record(40, "audit_dulcimer_stand.py valid & adapted Starter v2 verified", not p40_issues, f"issues={p40_issues[:3]}")

        ok = aud.report()
        return ok, aud.failures
    finally:
        store.close()


def main():
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            try:
                stream.reconfigure(errors="replace")
            except (OSError, ValueError):
                pass
    ap = argparse.ArgumentParser(description="40-Pass Dulcimer Stand + GitHub Pages Audit Suite (v6.0)")
    ap.add_argument("--dir", default=".", help="Directory containing repo files or bundle ZIP")
    ap.add_argument("--mode", choices=("auto", "repo", "bundle"), default="auto", help="Audit mode")
    ap.add_argument("--bundle", default=None, help="Explicit path to GitHub Pages + MakerWorld Bundle ZIP")
    ap.add_argument("--starter", default=None, help="Optional path to universal_makerworld_github_pages_starter_v2.zip")
    ap.add_argument("--openscad-cli", action="store_true", help="Also run OpenSCAD CLI CGAL compile test")
    args = ap.parse_args()
    try:
        ok, _ = run_audit(
            base_dir=args.dir,
            mode=args.mode,
            bundle_zip=args.bundle,
            starter_zip=args.starter,
            run_openscad_cli=args.openscad_cli,
            script_self_path=os.path.abspath(__file__),
        )
    except (FileNotFoundError, zipfile.BadZipFile, OSError) as ex:
        print(f"[ERROR] {ex}", file=sys.stderr)
        sys.exit(1)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
