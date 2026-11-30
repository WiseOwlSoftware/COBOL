## Entry 4189 — 2026-11-30 11:25 PST — PB6558: a spec's orientation runs over at most 86 files, the named sites first

Wave 20262222's plan went RED: group A of campaign PB2119 claims 650 files, and `make_dispatch_specs.orient_text` put all
of them on one `orient.py` command line (39,962 characters; Windows refuses more than 32,767, WinError 206). The block is
cut at 260 lines anyway, so the run now takes at most `ORIENT_LINES // 3` files, with the files the group claims by
member (the sites its notes name) first, and the block's last line says how many it left out. The selftest pins the
bound and the order. A `--no-record` re-render of wave 20262222's groups on the branch is GREEN. The wave did not launch
from this unit; the next wave unit plans it again.

