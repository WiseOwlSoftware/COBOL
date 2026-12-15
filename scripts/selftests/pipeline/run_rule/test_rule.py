#!/usr/bin/env python3
"""Cases of scripts/pipeline/run_rule.py (DESIGN-pipeline.md section 5.6): every build, test run and suite runner is
refused at the command position, however it is spelled; the same words as an argument, a path a reader names or quoted
text are not; and a filter term with no property is found.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/run_rule/test_rule.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

rr = selftest_cases.subject(__file__)   # scripts/pipeline/run_rule.py


def case_a_every_build_and_test_command_is_refused(expect):
    refused = {
        ("dotnet", "test", "x.csproj"): "dotnet test",
        ("dotnet", "build", "WiseOwl.Cobol.sln", "-c", "Debug"): "dotnet build",
        ("dotnet", "msbuild", "x.proj"): "dotnet msbuild",
        ("C:/Program Files/dotnet/dotnet.exe", "test"): "dotnet test",
        ("dotnet", "run", "--project", "src/x"): "dotnet run",
        ("msbuild.exe", "x.sln"): "msbuild",
        ("vstest.console.exe", "x.dll"): "vstest.console",
        ("pwsh", "-NoProfile", "-File", "scripts/build-local.ps1"): "scripts/build-local.ps1",
        ("pwsh", "scripts\\build-local.ps1", "-Priority", "BelowNormal"): "scripts/build-local.ps1",
        ("&", "./scripts/build-local.ps1"): "scripts/build-local.ps1",
        ("python", "-u", "scripts/self_tests.py", "--only", "x"): "scripts/self_tests.py",
        ("py", "E:/COBOL/scripts/gate.py", "--audits-only"): "scripts/gate.py",
        ("python3", "conformance-suite/harness/run.py"): "conformance-suite/harness/run.py",
        ("bash", "scripts/linux-gate.sh", "--legs", "unit"): "scripts/linux-gate.sh",
        ("FOO=1", "BAR=2", "dotnet", "test"): "dotnet test",
        ("nice", "-n", "5", "dotnet", "build"): "dotnet build",
        ("timeout", "600", "python", "scripts/self_tests.py"): "scripts/self_tests.py",
        ("xargs", "-n1", "dotnet", "test"): "dotnet test",
    }
    for words, want in refused.items():
        expect.equal(f"{' '.join(words)}", rr.refused(words), want)


def case_b_the_same_words_elsewhere_are_not_refused(expect):
    allowed = [
        ("python", "scripts/pipeline/cli.py", "run", "--cases", "unit:FullyQualifiedName~X"),
        ("python", "scripts/pipeline/cli.py", "run", "--", "dotnet", "test", "x.csproj"),
        ("dotnet", "--info"),
        ("dotnet", "E:/x/cobol.dll", "x.cbl"),
        ("dotnet", "tool", "restore"),
        ("git", "diff", "scripts/self_tests.py", "scripts/gate.py"),
        ("grep", "-n", "dotnet test", "scripts/build-local.ps1"),
        ("git", "commit", "-m", "dotnet test and build-local.ps1"),
        ("python", "-c", "import subprocess; subprocess.run(['dotnet', 'test'])"),
        ("python", "scripts/other_gate.py"),
        ("python", "run.py"),
        ("cat", "conformance-suite/harness/run.py"),
        (),
        ("FOO=1",),
    ]
    for words in allowed:
        expect.equal(f"{' '.join(words) or '(no words)'}", rr.refused(words), None)


def case_c_a_script_is_matched_on_whole_path_components(expect):
    expect.equal("a script's own path and a path ending in it",
                 [rr.script_of(w) for w in ("scripts/gate.py", "E:\\COBOL\\scripts\\gate.py", "./scripts/gate.py")],
                 ["scripts/gate.py"] * 3)
    expect.equal("a path that ends in another file's name is no script",
                 [rr.script_of(w) for w in ("scripts/my_gate.py", "xscripts/gate.py", "gate.py")], [None, None, None])


def case_d_a_filter_term_with_no_property_is_found(expect):
    expect.equal("bare terms", rr.bare_filter_terms("~Drift|FullyQualifiedName~X|!~Y&=Z"), ["~Drift", "!~Y", "=Z"])
    expect.equal("every term has a property", rr.bare_filter_terms("FullyQualifiedName~X|Name=Y"), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
