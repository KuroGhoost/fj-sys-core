import sys, re

ansi_re = re.compile(r"(?:\x1b|\033)\[[0-9;]*[A-Za-z]")
lines = [line.rstrip("\n") for line in sys.stdin if line.strip() != ""]
if not lines:
    sys.exit(0)

top = lines[0]
bottom = lines[-1] if len(lines) > 1 else top
body = lines[1:-1] if len(lines) > 2 else []

visible_w = len(ansi_re.sub("", top))
inner_w = max(1, visible_w - 2)

print(top)
for raw in body:
    trimmed = raw.rstrip()
    if trimmed.endswith("│"):
        trimmed = trimmed[:-1].rstrip()
    elif trimmed.endswith("\033[0m│"):
        trimmed = trimmed[:-4].rstrip()
    vis_len = len(ansi_re.sub("", trimmed))
    pad = max(0, inner_w - vis_len)
    print(f"{trimmed}{' ' * pad}\033[38;5;240m│\033[0m")
print(bottom)
