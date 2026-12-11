#!/usr/bin/env bash
# User-space WSL toolchain refresh for WiseOwl COBOL: every tool at the version toolchain.env names, the versions CI's
# ./.github/actions/setup-toolchain installs (parity target: CI and scripts/cloud/setup-env.sh).
# Run it again after toolchain.env moves (`python scripts/toolchain.py bump`): it installs the new versions, points
# ~/.local/bin at them, removes the versions it replaced, and ends with `toolchain.py check --scope host`. It exits 1
# naming every step that failed, and stops before the Python steps when the manifest's CPython is not installed.
set -u
log() { echo "[wsl-tooling] $*"; }
# Every step that fails is named here, and the script exits 1 naming them all (kb/Work PB7012): a refresh that reads
# DONE and exits 0 over a failed step leaves the host off the manifest with nothing red.
FAILED=()
fail() { log "$1 FAILED"; [ -z "${2:-}" ] || tail -5 "$2"; FAILED+=("$1"); }
SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$SCRIPTS/../toolchain.env"
# The installers' downloads and logs: a directory of this run's own, never fixed names in the machine-wide /tmp. Each
# failure prints its log's tail, so the directory goes when the script ends.
WORK="$(mktemp -d "${TMPDIR:-/tmp}/setup-wsl.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
TOOLS="$HOME/tools"
mkdir -p "$TOOLS" "$HOME/.local/bin"

# .NET SDK -> ~/.dotnet: the version CI builds with, installed the way CI installs it (scripts/install-tool.sh: the
# manifest's version, from its feeds in their order, never through the aka.ms redirect).
bash "$SCRIPTS/install-tool.sh" dotnet-sdk "$HOME/.dotnet" > "$WORK/dotnet-sdk.log" 2>&1 \
  && log "dotnet sdk $DOTNET_SDK_VERSION ok" || fail "dotnet sdk" "$WORK/dotnet-sdk.log"

# PATH wiring in ~/.profile (login shells) and ~/.bashrc (interactive)
for rc in "$HOME/.profile" "$HOME/.bashrc"; do
  grep -q 'DOTNET_ROOT="$HOME/.dotnet"' "$rc" 2>/dev/null || cat >> "$rc" <<'EOF'
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.local/bin:$PATH"
EOF
done
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.local/bin:$PATH"

# Every other tool install-tool.sh installs (its --list: the JDK for ANTLR, pwsh, gh, jq and uv today, the list
# `toolchain.py check` holds to TOOLS' install-tool rows) -> ~/tools/<tool>-<version>, each executable linked into
# ~/.local/bin, the way CI installs them (the publisher's release, checked against its checksum). A version the manifest
# does not name is removed once the new one is linked; a tool that fails is named by the closing check.
for tool in $(bash "$SCRIPTS/install-tool.sh" --list); do
  [ "$tool" != dotnet-sdk ] || continue   # installed into ~/.dotnet above
  version=$(bash "$SCRIPTS/install-tool.sh" --version "$tool")
  dir="$TOOLS/$tool-$version"
  if bash "$SCRIPTS/install-tool.sh" "$tool" "$dir" > "$WORK/$tool.log" 2>&1 && bin=$(bash "$SCRIPTS/install-tool.sh" --bin "$tool" "$dir"); then
    case "$tool" in jdk) exe=java ;; *) exe=$tool ;; esac
    ln -sf "$bin/$exe" "$HOME/.local/bin/$exe"
    for old in "$TOOLS/$tool"-*; do [ "$old" = "$dir" ] || [ ! -d "$old" ] || rm -rf "$old"; done
    log "$tool $version ok"
  else
    fail "$tool $version" "$WORK/$tool.log"
  fi
done
# A dotnet global tool pwsh would sit ahead of ~/.local/bin on PATH: the manifest's pwsh replaces it.
if [ -e "$HOME/.dotnet/tools/pwsh" ]; then dotnet tool uninstall --global PowerShell > /dev/null 2>&1 && log "removed the dotnet-tool pwsh"; fi

# semgrep (scripts/semgrep/verify.py) on its own uv-managed CPython: it cannot run on the project's yet (toolchain.env
# SEMGREP_PYTHON_VERSION says why).
uv tool install --force "semgrep==$SEMGREP_VERSION" --python "$SEMGREP_PYTHON_VERSION" --managed-python \
  > "$WORK/semgrep.log" 2>&1 && log "semgrep $SEMGREP_VERSION ok" || fail "semgrep" "$WORK/semgrep.log"

# Python: the manifest's CPython, uv-managed, as `python3` and `python` in ~/.local/bin.
uv python install "$PYTHON_VERSION" --default > "$WORK/uv-python.log" 2>&1 \
  && log "cpython $PYTHON_VERSION ok" || fail "cpython" "$WORK/uv-python.log"
PYTHON_EXE="$(uv python find --managed-python "$PYTHON_VERSION" 2>/dev/null)"
# Without the manifest's interpreter every step below would run under whatever `--python ""` resolves to (the system
# Python, whose site-packages is root's): stop here instead.
if [ -z "$PYTHON_EXE" ]; then
  fail "cpython $PYTHON_VERSION not found after its install; packages, pypkgs and the host check"
  log "FAILED: ${FAILED[*]}"; exit 1
fi

# Python packages the scripts import, kept at parity with the Windows dev box (latest versions):
# pymupdf (scripts/render-spec-page.py and the spec tools), scipy + numpy (statistics for process evaluations),
# pyyaml (scripts/hooks/tooling_check.py proves every agent role and skill frontmatter parses).
# The uv-managed interpreter is marked externally managed (PEP 668); it is user-space and ours, so install into it.
PY_PACKAGES="pymupdf scipy numpy pyyaml"
uv pip install --upgrade --system --break-system-packages --python "$PYTHON_EXE" $PY_PACKAGES \
  > "$WORK/uv-pip.log" 2>&1 && log "python packages ok ($PY_PACKAGES)" || fail "python packages" "$WORK/uv-pip.log"

log "pypkgs: $("$PYTHON_EXE" -c 'import pymupdf, scipy, numpy, yaml; print("pymupdf", pymupdf.VersionBind, "scipy", scipy.__version__, "numpy", numpy.__version__, "pyyaml", yaml.__version__)' 2>&1 | tail -1)"
# git comes from the git-core PPA, which installs only its newest release: the check below says whether it is the
# manifest's (a host check reads what each tool reports, never whether its source exists).
"$PYTHON_EXE" "$SCRIPTS/toolchain.py" check --scope host || FAILED+=("toolchain.py check --scope host")
if [ ${#FAILED[@]} -gt 0 ]; then log "FAILED: ${FAILED[*]}"; exit 1; fi
log "DONE"
