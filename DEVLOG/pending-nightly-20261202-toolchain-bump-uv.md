## Nightly 2026-12-02: the toolchain bump (uv 0.13.12)

The nightly (run 46828093477) was red on `latest` alone: `python scripts/toolchain.py latest` printed `BEHIND — uv
0.13.10 → 0.13.12`. `python scripts/toolchain.py bump` moved toolchain.env and scripts/cloud/setup-env.sh together. The
dev box follows in the same change by `winget upgrade --id astral-sh.uv` (now `uv 0.13.12 (093e301bd 2026-12-01)`).
