#!/usr/bin/env python3
"""Assemble the monograph: expand {{lean ...}}, {{fortran ...}}, {{cpp ...}}, {{output ...}},
{{include ...}} placeholders from the real, compiled sources, then run pandoc."""
import re, subprocess, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
T = ROOT / "text"
DECL = r"^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(theorem|def|structure|lemma)\s+"

def lean_decl(fname, kind, name):
    lines = (ROOT / "EpiLean" / fname).read_text().splitlines()
    pat = re.compile(DECL + re.escape(name) + r"\b")
    idx = next((i for i, l in enumerate(lines) if pat.match(l)), None)
    if idx is None: sys.exit(f"decl {name} not found in {fname}")
    start = idx
    if start > 0 and lines[start-1].rstrip().endswith("-/"):
        j = start - 1
        while not lines[j].lstrip().startswith("/--"): j -= 1
        start = j
    end = idx
    while end + 1 < len(lines) and lines[end+1].strip() != "": end += 1
    return "\n".join(lines[start:end+1])

def lean_region(fname, tag):
    lines = (ROOT / "EpiLean" / fname).read_text().splitlines()
    idx = next((i for i, l in enumerate(lines) if l.startswith("-- " + tag + " ")), None)
    if idx is None: sys.exit(f"region {tag} not found in {fname}")
    end = idx + 1
    while end < len(lines) and not lines[end].startswith("-- §") and not lines[end].startswith("end "): end += 1
    while lines[end-1].strip() == "": end -= 1
    return "\n".join(lines[idx:end])

def repl(m):
    parts = m.group(1).split()
    if parts[0] == "lean":
        body = lean_region(parts[1], parts[3]) if parts[2] == "region" else lean_decl(parts[1], parts[2], parts[3])
        return "```lean\n" + body + "\n```"
    if parts[0] == "fortran":
        a, b = map(int, parts[3].split("-"))
        src = (ROOT / "fortran" / parts[1]).read_text().splitlines()[a-1:b]
        return "```fortran\n" + "\n".join(src) + "\n```"
    if parts[0] == "cpp":
        a, b = map(int, parts[3].split("-"))
        src = (ROOT / "cpp" / parts[1]).read_text().splitlines()[a-1:b]
        return "```cpp\n" + "\n".join(src) + "\n```"
    if parts[0] == "output":
        out = (ROOT / "fortran" / "run_output.txt").read_text()
        sec = out.split("=== " + parts[1] + "\n")[1].split("\n=== ")[0].rstrip()
        return "```text\n" + sec + "\n```"
    if parts[0] == "include":
        return "```text\n" + (T / parts[1]).read_text().rstrip() + "\n```"
    sys.exit("bad placeholder " + m.group(0))

files = sorted(T.glob("0*.md"))
text = "\n\n".join(re.sub(r"\{\{(.+?)\}\}", repl, f.read_text()) for f in files)
(T / "monograph.md").write_text(text)
cmd = ["pandoc", str(T / "monograph.md"), "-o", str(ROOT / "Modeling-Epidemics-in-Lean.pdf"),
       "--pdf-engine=xelatex", "--toc", "--number-sections", "-H", str(T / "header.tex"),
       "--resource-path", str(T), "--highlight-style", "tango",
       "-V", "documentclass=report", "-V", "geometry:margin=0.95in", "-V", "fontsize=10pt",
       "-V", "mainfont=DejaVu Serif", "-V", "monofont=DejaVu Sans Mono", "-V", "monofontoptions=Scale=0.85",
       "-V", "mathfont=latinmodern-math.otf" , "-V", "linkcolor=blue", "-V", "colorlinks=true",
       "--syntax-definition", str(T / "lean4.xml")]
print(" ".join(cmd)); subprocess.run(cmd, check=True, cwd=T)
