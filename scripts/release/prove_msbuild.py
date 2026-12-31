#!/usr/bin/env python3
"""prove_msbuild.py — COBOL projects built by the .NET SDK from the release's packages, as a user builds them (DESIGN-USER-DOCUMENTATION.md
section 6.1).

    python scripts/release/prove_msbuild.py --packages DIR [--compiler COBOL.DLL] [--only NAME]... [--keep]

DIR holds the packages of one release. Each proof below writes a project outside the repository, builds it with the dotnet command and
compares what the build says and makes with what the manual's page "Building with MSBuild" says. prove_release.py runs them all on the release's own packages.
The unit test MsBuildSdkTests runs them on every change: with --compiler, DIR needs only the runtime's and the SDK's packages (and the
templates'), and the projects are compiled by the compiler that was just built.

Nothing of the user's is read or written (proof_environment). Exit status: 0 proven, 1 not, 2 a usage error.
"""
from __future__ import annotations

import argparse
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Callable
from xml.sax.saxutils import quoteattr

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from standard_streams import ensure_utf8  # noqa: E402

#: The manual's page, whose examples the proof `manual` builds.
MANUAL = HERE.parents[1] / "docs" / "manual" / "msbuild.md"
SDK, TEMPLATES = "WiseOwl.COBOL.Sdk", "WiseOwl.COBOL.Templates"
#: One line of a build: file(line,column): severity CODE: message [project].
_DIAGNOSTIC = re.compile(r"^\s*(?P<file>.+?)(?:\((?P<line>\d+),(?P<column>\d+)\))?\s*: (?P<severity>error|warning) (?P<code>[A-Za-z]+\d+)?\s*: (?P<text>.*?)(?: \[[^\]]*\])?$")


class NotProven(Exception):
    """A step that did not do what a user of the packages needs."""


def proof_environment(work: Path) -> dict[str, str]:
    """The environment of a dotnet command that reads and writes nothing of the user's: its home and package cache are in `work`, and no
    process it starts stays behind."""
    dotnet = shutil.which("dotnet")
    if dotnet is None:
        raise NotProven("no dotnet command is on the PATH")
    # A tool's launcher finds the runtime by DOTNET_ROOT where the SDK is not in the platform's own place, as every tool's does. What an outer
    # dotnet command tells the ones it starts is not a user's, and neither is a default of the compiler.
    outer = {k: v for k, v in os.environ.items() if not k.upper().startswith(("MSBUILD", "WISEOWL_COBOL_")) and k.upper() not in ("DOTNET_HOST_PATH", "CONFIGURATION")}
    return {"DOTNET_ROOT": str(Path(dotnet).resolve().parent)} | outer | {
        "DOTNET_CLI_HOME": str(work / "home"), "NUGET_PACKAGES": str(work / "package-cache"),
        "DOTNET_ADD_GLOBAL_TOOLS_TO_PATH": "0", "DOTNET_GENERATE_ASPNET_CERTIFICATE": "0", "DOTNET_NOLOGO": "1",
        "DOTNET_CLI_TELEMETRY_OPTOUT": "1", "DOTNET_CLI_UI_LANGUAGE": "en", "MSBUILDDISABLENODEREUSE": "1", "UseSharedCompilation": "false"}


def nuget_config(packages: Path) -> str:
    """A nuget.config that makes `packages` the only source, whatever the user's own says."""
    return (f"<configuration><packageSources><clear /><add key=\"release\" value={quoteattr(str(packages))} />"
            "</packageSources><packageSourceMapping><clear /></packageSourceMapping></configuration>\n")


def program(name: str, *statements: str, data: str = "", repository: str = "", head: str = "", ends: bool = True) -> str:
    """A program in free form."""
    return "\n".join(filter(None, [
        head, "identification division.", f"program-id. {name}.",
        f"environment division.\nconfiguration section.\nrepository.\n{repository}." if repository else "", data,
        "procedure division." if "linkage" not in data else "", *statements, f"end program {name}." if ends else ""])) + "\n"


class Projects:
    """Where the proofs write their projects, and how they build them."""

    def __init__(self, work: Path, packages: Path, version: str, environment: dict[str, str], compiler: Path | None):
        self.work, self.packages, self.version, self.environment, self.compiler = work, packages, version, environment, compiler
        work.mkdir(parents=True, exist_ok=True)
        (work / "nuget.config").write_text(nuget_config(packages), encoding="utf-8", newline="\n")
        # MSBuild and NuGet look for these files up the tree, so nothing above the projects takes part.
        for name in ("Directory.Build.props", "Directory.Build.targets", "Directory.Packages.props"):
            (work / name).write_text("<Project />\n", encoding="utf-8", newline="\n")
        if compiler:
            (work / "Directory.Build.props").write_text(
                f"<Project><PropertyGroup><CobolCompilerPath>{compiler}</CobolCompilerPath></PropertyGroup></Project>\n", encoding="utf-8", newline="\n")

    def write(self, files: dict[str, str]) -> None:
        for name, text in files.items():
            path = self.work / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8", newline="\n")

    def cobol(self, name: str, properties: str = "", items: str = "", files: dict[str, str] | None = None) -> Path:
        """The COBOL project `name` in a folder of its name; the folder."""
        self.write({f"{name}/{name}.cobproj": f"<Project Sdk=\"{SDK}/{self.version}\">\n  <PropertyGroup>{properties}</PropertyGroup>\n"
                                             f"  <ItemGroup>{items}</ItemGroup>\n</Project>\n"} | {f"{name}/{k}": v for k, v in (files or {}).items()})
        return self.work / name

    def csharp(self, name: str, items: str, code: str) -> Path:
        self.write({f"{name}/{name}.csproj": "<Project Sdk=\"Microsoft.NET.Sdk\"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net11.0"
                                             "</TargetFramework><TreatWarningsAsErrors>true</TreatWarningsAsErrors></PropertyGroup>"
                                             f"<ItemGroup>{items}</ItemGroup></Project>\n", f"{name}/{name}.cs": code})
        return self.work / name

    def dotnet(self, at: Path, *arguments: str | Path, fails: bool = False, environment: dict[str, str] | None = None) -> str:
        """What the dotnet command prints, run in `at`. It must succeed, or with `fails` fail."""
        done = subprocess.run(["dotnet", *map(str, arguments)], cwd=at, env=self.environment | (environment or {}), capture_output=True, text=True,
                              encoding="utf-8", errors="replace", stdin=subprocess.DEVNULL)
        if (done.returncode != 0) != fails:
            raise NotProven(f"dotnet {' '.join(map(str, arguments))} in {at.name} exited {done.returncode}:\n{done.stdout}{done.stderr}")
        return done.stdout


def expect(what: str, found: object, wanted: object) -> None:
    if found != wanted:
        raise NotProven(f"{what}: {found!r}, not {wanted!r}")


def lines(text: str) -> list[str]:
    return [ln.rstrip() for ln in text.splitlines() if ln.strip()]


def files(at: Path) -> set[str]:
    return {p.relative_to(at).as_posix() for p in at.rglob("*") if p.is_file()} if at.is_dir() else set()


def diagnostics(output: str, at: Path) -> list[tuple[str, str, str, int, int]]:
    """The errors and warnings of a build, each once: severity, code, file (from `at`), line, column.
    The code is empty where the compiler's message has none."""
    found = []
    for m in map(_DIAGNOSTIC.match, output.splitlines()):
        if m:
            file = Path(m["file"].strip())
            one = (m["severity"], m["code"] or "", file.relative_to(at).as_posix() if file.is_relative_to(at) else str(file), int(m["line"] or 0), int(m["column"] or 0))
            if one not in found:
                found.append(one)
    return found


def report(at: Path) -> Path:
    return at / "obj" / "Debug" / "net11.0" / f"{at.name}.cobol.json"


EXE = "<OutputType>Exe</OutputType>"
FREE = "<CobolSourceFormat>free</CobolSourceFormat>"
FIXED_HELLO = """       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "Hello from COBOL"
           STOP RUN.
"""
ADDTAX = """identification division.
program-id. ADDTAX.
data division.
linkage section.
01 amount pic 9(6)v99.
01 rate pic v999.
01 total pic 9(6)v99.
procedure division using by value amount rate returning total.
compute total rounded = amount * (1 + rate)
goback.
end program ADDTAX.
"""


#: A repository that states its package versions in one place, the runtime's for its C# projects among them.
CENTRAL = ("<Project><PropertyGroup><ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally></PropertyGroup><ItemGroup>"
           "<PackageVersion Include=\"WiseOwl.COBOL.Runtime\" Version=\"{}\" /></ItemGroup></Project>\n")


def one_program(p: Projects) -> None:
    """build, run, publish, pack and clean of the smallest project, in a repository with central package versions."""
    at = p.cobol("hello", EXE, files={"hello.cob": FIXED_HELLO, "Directory.Packages.props": CENTRAL.format(p.version)})
    p.dotnet(at, "build")
    expect("dotnet run prints", lines(p.dotnet(at, "run", "--no-build")), ["Hello from COBOL"])
    made = files(at / "bin")
    for name in ("hello.dll", "hello.pdb", "hello.runtimeconfig.json", "hello.deps.json", "WiseOwl.Cobol.Runtime.dll"):
        if f"Debug/net11.0/{name}" not in made:
            raise NotProven(f"the build made no {name}: {sorted(made)}")
    configured = json.loads((at / "bin/Debug/net11.0/hello.runtimeconfig.json").read_text(encoding="utf-8-sig"))["runtimeOptions"]
    expect("the garbage collector is concurrent", configured.get("configProperties", {}).get("System.GC.Concurrent"), False)
    expect("the delay before .NET counts calls is", configured.get("configProperties", {}).get("System.Runtime.TieredCompilation.CallCountingDelayMs"), 0)
    # What the .NET SDK would do for the C# compiler, asked of a whole solution on the command line.
    p.dotnet(at, "build", "-p:ProduceReferenceAssembly=true", "-p:ImplicitUsings=enable", "-p:GenerateDocumentationFile=true", "-p:DebugType=embedded")
    p.dotnet(at, "publish", "-o", at / "out")
    done = subprocess.run([str(at / "out" / ("hello.exe" if os.name == "nt" else "hello"))], env=p.environment, capture_output=True, text=True)
    expect("the published program prints", (done.returncode, lines(done.stdout)), (0, ["Hello from COBOL"]))
    p.dotnet(at, "clean")
    p.dotnet(at, "clean", "-c", "Release")
    left = {f for f in files(at / "bin") | files(at / "obj") if "cobol" in f.rsplit("/", 1)[-1] and "cobproj" not in f or f.endswith((".dll", ".pdb", "/hello.exe", ".g.cs", ".runtimeconfig.json"))}
    expect("dotnet clean leaves", left, set())


def several_sources(p: Projects) -> None:
    """Sources in subfolders and both forms in one assembly, a copybook folder, and which program starts."""
    at = p.cobol("several", EXE + "<CobolCopy>books</CobolCopy>", files={
        "books/item.cpy": "       01 n pic 9(4).\n",
        "parts/first.cob": ">>SOURCE FORMAT FREE\n" + program("first1", "display \"FIRST\"."),
        "parts/helper.cbl": ">>SOURCE FORMAT FREE\nidentification division.\nprogram-id. helper.\ndata division.\nlinkage section.\ncopy \"item.cpy\".\n"
                            "procedure division using n.\nadd 1 to n display \"HELPER \" n.\n",
        "Several.cob": "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. MAINP.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n"
                       "       COPY \"item.cpy\".\n       PROCEDURE DIVISION.\n           MOVE 41 TO N.\n           CALL \"HELPER\" USING N.\n           DISPLAY \"MAIN \" N.\n"})
    expect("the source named as the project starts", lines(p.dotnet(at, "run")), ["HELPER 0042", "MAIN 0042"])
    expect("StartupObject starts", lines(p.dotnet(at, "run", "-p:StartupObject=FIRST1")), ["FIRST"])
    (at / "Several.cob").rename(at / "main.cob")
    expect("no rule names a main program", diagnostics(p.dotnet(at, "build", fails=True), at), [("error", "COBOLSDK03", "several.cobproj", 0, 0)])
    p.dotnet(at, "build", "-p:OutputType=Library")
    expect("a main program no source has", diagnostics(p.dotnet(at, "build", "-p:StartupObject=NOSUCH", fails=True), at), [("error", "COBOLSDK03", "several.cobproj", 0, 0)])


def main_program(p: Projects) -> None:
    """Sources with extensions in any case that name each other, and what a project without a source or without a program to start is told."""
    # The case of an extension's letters says nothing, and two sources may name each other in their REPOSITORY paragraphs.
    each = "data division.\nlinkage section.\n01 n pic 9.\nprocedure division using n."
    cased = p.cobol("cased", EXE + FREE, files={
        "cased.COB": program("cased1", "call ping using n.", data="data division.\nworking-storage section.\n01 n pic 9 value 2.", repository="program ping"),
        "ping.CBL": program("ping recursive", "display \"PING \" n call pong using n.", data=each, repository="program pong", ends=False),
        "low/pong.cBl": program("pong recursive", "display \"PONG \" n if n > 1 subtract 1 from n call ping using n end-if.", data=each, repository="program ping", ends=False)})
    expect("sources of any case that name each other", lines(p.dotnet(cased, "run")), ["PING 2", "PONG 2", "PING 1", "PONG 1"])
    empty = p.cobol("empty", EXE + FREE, "<Compile Include=\"gone.cob\" Condition=\"'$(Gone)' == 'true'\" />")
    expect("a project with no source", diagnostics(p.dotnet(empty, "build", fails=True), empty), [("error", "COBOLSDK01", "empty.cobproj", 0, 0)])
    expect("a source that is not there", diagnostics(p.dotnet(empty, "build", "-p:Gone=true", fails=True), empty), [("error", "COBOLSDK01", "empty.cobproj", 0, 0)])
    # An Exe with no program fails the build and the publication, whatever the first build left, and has no output.
    (empty / "empty.cob").write_text("identification division.\nfunction-id. f1.\ndata division.\nlinkage section.\n01 r pic 9.\nprocedure division returning r.\nmove 7 to r.\nend function f1.\n",
                                     encoding="utf-8", newline="\n")
    for command in ("build", "publish"):
        expect(f"{command} of an Exe with no program", diagnostics(p.dotnet(empty, command, fails=True), empty), [("error", "COBOLSDK03", "empty.cobproj", 0, 0)])
    expect("and its output", {f for f in files(empty) if f.endswith(("empty.dll", "empty.exe", ".pdb", "/empty"))}, set())


#: Each option's property with a value, and the arguments the compiler is given for it. CobolStrict cannot be true beside CobolPermissive: `compatibility` proves it.
OPTIONS = {
    "CobolStd": ("2014", ["--std", "2014"]), "CobolPermissive": ("true", ["--permissive"]), "CobolStrict": ("false", None), "CobolCompat": ("gnucobol", ["--compat", "gnucobol"]), "CobolCopy": ("a;b%3Bc", ["--copy", "a", "--copy", "b;c"]),
    "CobolSourceFormat": ("free", ["--source-format", "free"]), "CobolSignEncoding": ("ascii", ["--sign-encoding", "ascii"]),
    "CobolNumericDisplay": ("digits", ["--numeric-display", "digits"]), "CobolBackend": ("srm", ["--backend", "srm"]),
    "CobolEmitCSharp": ("false", None), "CobolFlagExtensions": ("true", ["--flag-extensions"]),
    "CobolConformanceChecking": ("off", ["--conformance-checking", "off"]), "CobolTimings": ("true", ["--timings"]),
    "CobolRepository": ("a;b", ["--repository", "a", "--repository", "b"]), "CobolRepositoryUpdate": ("true", ["--repository-update", "on"]),
    "CobolRepositoryCheck": ("off", ["--repository-check", "off"]), "CobolRepositoryDefinitions": ("on", ["--repository-definitions", "on"]),
    "CobolListing": ("on", ["--listing", "on"]), "CobolListingOutput": ("listings/app", ["--listing-output", "listings/app"]),
    "CobolListingFormat": ("text;json", ["--listing-format", "text", "--listing-format", "json"]),
    "CobolListingSections": ("source;options", ["--listing-sections", "source,options"]), "CobolListingPageLength": ("50", ["--listing-page-length", "50"]),
    "CobolListingPageWidth": ("120", ["--listing-page-width", "120"]), "CobolSuppress": ("COBOL2297", ["--suppress", "COBOL2297"]),
    "NoWarn": ("CS1591;COBOL2187", ["--suppress", "?COBOL2187"]), "TreatWarningsAsErrors": ("true", ["--warning-as-error", "all"]),
    "WarningsAsErrors": ("NU1605;COBOL2187", ["--warning-as-error", "?COBOL2187"]), "WarningsNotAsErrors": ("COBOL2187", ["--warning-not-as-error", "?COBOL2187"]),
    "CobolAdditionalOptions": ("--listing-page-length 40", None)}


def options(p: Projects) -> None:
    """Every option of the command is a property, and the compiler takes it; an option it refuses is an error of the build."""
    at = p.cobol("options", FREE + "".join(f"<{name}>{value}</{name}>" for name, (value, _) in OPTIONS.items() if name not in ("CobolSourceFormat", "CobolAdditionalOptions")),
                 files={"options.cob": program("options1", "display \"X\"."), "a/x.cpy": "", "b/x.cpy": "", "b;c/x.cpy": ""})
    said = p.dotnet(at, "build")
    if not re.search(r"^\s*total\s+[\d.]+", said, re.M):
        raise NotProven(f"a build does not show the table of CobolTimings:\n{said}")
    given = [ln[1:-1] for ln in (at / "obj/Debug/net11.0/options.cobol.rsp").read_text(encoding="utf-8").splitlines() if ln.startswith('"')]
    for name, (_, arguments) in OPTIONS.items():
        if arguments and not any(given[i:i + len(arguments)] == arguments for i in range(len(given))):
            raise NotProven(f"the property {name} does not give the compiler {arguments}: {given}")
    if not {"listings/app.lst", "listings/app.lst.json"} <= files(at):
        raise NotProven(f"CobolListingOutput wrote no listing there: {sorted(files(at))}")
    refused = p.dotnet(at, "build", "-p:CobolStd=1999", fails=True)
    expect("a value the compiler refuses", [d[:3] for d in diagnostics(refused, at)], [("error", "COBOLSDK05", "options.cobproj")])
    if "1999" not in refused:
        raise NotProven(f"the error does not say what is wrong:\n{refused}")
    # A command line's fault and its list of options come on two streams, in either order.
    odd = p.csharp("odd", "", "System.Console.WriteLine(\"the options\"); System.Console.WriteLine(); System.Console.WriteLine(\"more\"); System.Threading.Thread.Sleep(300); "
                              "System.Console.Error.WriteLine(\"the reason {0}\"); return 1;")
    p.dotnet(odd, "build", "-p:AssemblyName=cobol")
    said = p.dotnet(at, "build", f"-p:CobolCompilerPath={odd / 'bin/Debug/net11.0/cobol.dll'}", fails=True)
    if not re.search(r"COBOLSDK05: .*exit status 1: the reason \{0\}\s*(\[|$)", said, re.M):
        raise NotProven(f"the error is not the reason the compiler gave:\n{said}")
    p.dotnet(at, "clean")
    left = files(at) - {"options.cobproj", "options.cob", "a/x.cpy", "b/x.cpy", "b;c/x.cpy"}
    expect("dotnet clean leaves of the listing", {f for f in left if not f.startswith("obj/")}, set())


#: What the C# project of the proof `statement` reads back of the COBOL assembly: its version and texts, the version Windows shows, and its resources with their contents.
STATEMENT = """using System.Diagnostics; using System.Reflection;
var a = Assembly.Load("stated");
System.Console.WriteLine(a.GetName().Version + "|" + a.GetName().GetPublicKey()!.Length);
foreach (var one in a.GetCustomAttributesData())
    if (one.AttributeType.FullName!.StartsWith("System.Reflection.Assembly") || one.AttributeType.Name is "TargetFrameworkAttribute" or "NeutralResourcesLanguageAttribute")
        System.Console.WriteLine(one.AttributeType.Name + "|" + string.Join("|", one.ConstructorArguments.Select(v => v.Value)));
var shown = FileVersionInfo.GetVersionInfo(a.Location);
System.Console.WriteLine($"{shown.FileVersion}|{shown.ProductVersion}|{shown.CompanyName}");
foreach (string name in a.GetManifestResourceNames().Order(System.StringComparer.Ordinal))
{
    using var text = new StreamReader(a.GetManifestResourceStream(name)!);
    System.Console.WriteLine(name + (name.EndsWith(".resources") ? "" : "=" + text.ReadToEnd()));
}
foreach (string culture in new[] { "en", "fr" })
    System.Console.WriteLine(new System.Resources.ResourceManager("stated.Words", a).GetString("Hello", new System.Globalization.CultureInfo(culture)));
"""
RESX = "<root><resheader name=\"resmimetype\"><value>text/microsoft-resx</value></resheader><data name=\"Hello\"><value>{}</value></data></root>\n"


def compatibility(p: Projects) -> None:
    """A program that breaks a rule whose meaning is clear compiles with a warning, CobolStrict refuses it, and CobolCompat sets the default of CobolSignEncoding."""
    at = p.cobol("compatibility", EXE + FREE, files={"compatibility.cob": program(
        "compat1", "display\"SIGN \"x.", data="data division.\nworking-storage section.\n01 n pic s9(3) value -123.\n01 x redefines n pic x(3).")})
    expect("with CobolStrict", {d[:2] for d in diagnostics(p.dotnet(at, "build", "-p:CobolStrict=true", fails=True), at)}, {("error", "COBOL2633")})
    expect("without a property", {d[:2] for d in diagnostics(p.dotnet(at, "build"), at)}, {("warning", "COBOL2633")})
    expect("the program prints", lines(p.dotnet(at, "run", "--no-build")), ["SIGN 12L"])
    mode = "-p:CobolCompat=gnucobol"
    p.dotnet(at, "build", mode)
    expect("with CobolCompat it prints", lines(p.dotnet(at, "run", "--no-build")), ["SIGN 12s"])
    p.dotnet(at, "build", mode, "-p:CobolSignEncoding=ibm")
    expect("and with CobolSignEncoding", lines(p.dotnet(at, "run", "--no-build")), ["SIGN 12L"])


def statement(p: Projects) -> None:
    """The assembly states what the project's properties say, as a C# project's does, and carries its EmbeddedResource items; neither compiles again
    without a change. The project has a list of target frameworks, and C# references it."""
    key = bytes.fromhex("0024000004800000940000000602000000240000525341310004000001000100") + bytes(range(1, 128)) + b"\x81"   # a public key as sn -p writes one, of a modulus no one has the factors of
    at = p.cobol("stated", FREE + "<TargetFrameworks>net11.0</TargetFrameworks><SignAssembly>true</SignAssembly><PublicSign>true</PublicSign><AssemblyOriginatorKeyFile>key.snk</AssemblyOriginatorKeyFile>"
                 "<ApplicationIcon>app.ico</ApplicationIcon><Version>1.2.3-beta</Version><FileVersion>4.5.6.7</FileVersion><Company>The \"Owl\" Co</Company><Description>one\ntwo</Description>"
                 "<NeutralLanguage>en</NeutralLanguage><IncludeSourceRevisionInInformationalVersion>false</IncludeSourceRevisionInInformationalVersion>",
                 "<EmbeddedResource Include=\"texts/greeting.txt\" /><EmbeddedResource Include=\"rates.dat\" LogicalName=\"RATES\" />"
                 "<AssemblyMetadata Include=\"Team\" Value=\"Payroll\" /><AssemblyAttribute Include=\"System.CLSCompliantAttribute\"><_Parameter1>true</_Parameter1></AssemblyAttribute>",
                 {"stated.cob": program("stated1", "continue."), "texts/greeting.txt": "hello", "rates.dat": "8 %",
                  "Words.resx": RESX.format("hello"), "Words.fr.resx": RESX.format("bonjour")})
    (at / "key.snk").write_bytes(key)
    reader = p.csharp("reader", "<ProjectReference Include=\"../stated/stated.cobproj\" />", STATEMENT.replace("using System.Diagnostics;", "using System.Linq; using System.IO; using System.Diagnostics;"))
    built = p.dotnet(reader, "build")
    expect("what a COBOL assembly cannot carry", diagnostics(built, at), [("warning", "COBOLSDK04", "stated.cobproj", 0, 0)])
    if not all(name in built for name in ("CLSCompliantAttribute", "ApplicationIcon")):
        raise NotProven(f"the build does not name what it leaves out:\n{built}")
    said = lines(p.dotnet(reader, "run", "--no-build"))
    expect("the assembly states", said[0:1] + sorted(said[1:-6]) + said[-6:], [
        "1.2.3.0|160", "AssemblyCompanyAttribute|The \"Owl\" Co", "AssemblyConfigurationAttribute|Debug", "AssemblyDescriptionAttribute|one", "AssemblyFileVersionAttribute|4.5.6.7",
        "AssemblyInformationalVersionAttribute|1.2.3-beta", "AssemblyMetadataAttribute|Team|Payroll", "AssemblyProductAttribute|stated", "AssemblyTitleAttribute|stated",
        "NeutralResourcesLanguageAttribute|en", "TargetFrameworkAttribute|.NETCoreApp,Version=v11.0", "two",
        "4.5.6.7|1.2.3-beta|The \"Owl\" Co", "RATES=8 %", "stated.Words.resources", "stated.texts.greeting.txt=hello", "hello", "bonjour"])
    made = report(at).stat().st_mtime_ns
    p.dotnet(at, "build")
    expect("nothing changed: compiled", report(at).stat().st_mtime_ns != made, False)
    (at / "rates.dat").write_text("9 %", encoding="utf-8", newline="\n")
    p.dotnet(at, "build")
    expect("a resource changed: compiled", report(at).stat().st_mtime_ns != made, True)
    unsigned = p.dotnet(at, "build", "-p:AssemblyOriginatorKeyFile=", fails=True)
    expect("a signature without a key", diagnostics(unsigned, at), [("error", "COBOLSDK03", "stated.cobproj", 0, 0)])


def references(p: Projects) -> None:
    """C# calls COBOL and COBOL calls COBOL, each by a ProjectReference: a program, a function and a class; a solution builds
    them in parallel."""
    p.cobol("taxes", FREE, files={"addtax.cob": ADDTAX, "units/twice.cob":
        "identification division.\nfunction-id. twice.\ndata division.\nlinkage section.\n01 x pic 9(4).\n01 r pic 9(4).\n"
        "procedure division using x returning r.\ncompute r = x * 2.\nend function twice.\n",
        "units/account.cob": "identification division.\nclass-id. account inherits from base.\nenvironment division.\nconfiguration section.\nrepository.\nclass base.\n"
        "identification division.\nobject.\nprocedure division.\nidentification division.\nmethod-id. greet.\nprocedure division.\ndisplay \"ACCOUNT\".\nend method greet.\n"
        "end object.\nend class account.\n", "units/show.cob": program("show", "display \"SHOW\".")})
    reference = "<ProjectReference Include=\"../taxes/taxes.cobproj\" />"
    caller = p.cobol("caller", EXE + FREE, reference, {"caller.cob": program(
        "caller1", "call \"show\"", "display twice(21)", "invoke account \"new\" returning acc", "invoke acc \"greet\".",
        data="data division.\nworking-storage section.\n01 acc usage object reference account.", repository="function twice class account")})
    expect("COBOL calls COBOL", lines(p.dotnet(caller, "run")), ["SHOW", "0042", "ACCOUNT"])
    host = p.csharp("host", reference, "WiseOwl.Cobol.Runtime.Control.RunUnit.Run(_ => System.Console.WriteLine(Cobol.taxes.ADDTAX.Call(100.00m, 0.08m)"
                                       ".ToString(\"0.00\", System.Globalization.CultureInfo.InvariantCulture)));\n")
    expect("C# calls COBOL", lines(p.dotnet(host, "run")), ["108.00"])
    # A solution in the older format, whose two configurations are two builds; the proof `manual` has one in the other.
    at = p.work / "solution"
    at.mkdir()
    p.dotnet(at, "new", "sln", "-n", "all", "-f", "sln")
    p.dotnet(at, "sln", "all.sln", "add", "../taxes/taxes.cobproj", "../caller/caller.cobproj", "../host/host.csproj")
    p.dotnet(at, "build", "all.sln", "-m", "-c", "Release")
    if not (caller / "bin/Release/net11.0/taxes.dll").is_file():
        raise NotProven("the solution's build did not bring taxes.dll to its caller")


BOX = """identification division.
class-id. box inherits from base.
environment division.
configuration section.
repository.
class base.
object.
data division.
working-storage section.
01 v pic 9(3) value 42.
procedure division.
method-id. show.
procedure division.
display "BOX " v.
end method show.
end object.
end class box.
"""
HOLD = """identification division.
class-id. hold inherits from base using elem.
environment division.
configuration section.
repository.
class base
class elem.
object.
data division.
working-storage section.
01 item usage object reference elem.
procedure division.
method-id. put.
data division.
linkage section.
01 x usage object reference elem.
procedure division using x.
set item to x.
end method put.
method-id. show-it.
procedure division.
invoke item "show".
end method show-it.
end object.
end class hold.
"""


def further_assemblies(p: Projects) -> None:
    """An expansion of a parameterized class is an assembly of its own, and it goes wherever the project's assembly goes."""
    p.cobol("holds", FREE, files={"box.cob": BOX, "hold.cob": HOLD})
    p.cobol("boxes", FREE, "<ProjectReference Include=\"../holds/holds.cobproj\" />", {"boxes.cob": program(
        "boxes1", "invoke box \"new\" returning b", "invoke hold-box \"new\" returning hb", "invoke hb \"put\" using b", "invoke hb \"show-it\".",
        data="data division.\nworking-storage section.\n01 b usage object reference box.\n01 hb usage object reference hold-box.",
        repository="class box class hold class hold-box expands hold using box")})
    at = p.cobol("user", EXE + FREE, "<ProjectReference Include=\"../boxes/boxes.cobproj\" />", {"user.cob": program("user1", "call \"boxes1\".")})
    expect("a program two projects away uses it", lines(p.dotnet(at, "run")), ["BOX 042"])
    p.dotnet(at, "publish", "-o", at / "out")
    expect("and so does the published one", lines(p.dotnet(at, "out/user.dll")), ["BOX 042"])
    p.dotnet(p.work / "boxes", "publish", "-o", p.work / "published")
    expect("the library published with it", sorted(f.lower() for f in files(p.work / "published") if f.endswith(".dll")),
           ["boxes.dll", "hold-box.dll", "holds.dll", "wiseowl.cobol.runtime.dll"])
    p.dotnet(p.work / "boxes", "pack", "-o", p.work / "feed")
    with zipfile.ZipFile(p.work / "feed" / "boxes.1.0.0.nupkg") as z:
        expect("the package holds", sorted(n.lower() for n in z.namelist() if n.startswith("lib/")), ["lib/net11.0/boxes.dll", "lib/net11.0/hold-box.dll"])


def packed(p: Projects) -> None:
    """A library is packed as a C# one is, with the runtime as its dependency, and a project that references the package calls it."""
    at = p.cobol("taxlib", FREE, files={"addtax.cob": ADDTAX})
    p.dotnet(at, "pack", "-o", p.work / "feed")
    with zipfile.ZipFile(p.work / "feed" / "taxlib.1.0.0.nupkg") as z:
        expect("the package holds", sorted(n for n in z.namelist() if n.startswith("lib/")), ["lib/net11.0/taxlib.dll"])
        spec = z.read("taxlib.nuspec").decode("utf-8")
    if f'<dependency id="WiseOwl.COBOL.Runtime" version="{p.version}"' not in spec or "win-x64" in spec:
        raise NotProven(f"the package's dependencies are not the runtime alone:\n{spec}")
    user = p.csharp("packuser", "<PackageReference Include=\"taxlib\" Version=\"1.0.0\" />",
                    "WiseOwl.Cobol.Runtime.Control.RunUnit.Run(_ => System.Console.WriteLine(Cobol.taxlib.ADDTAX.Call(50m, 0.1m) == 55m));\n")
    p.dotnet(user, "build", "--source", p.packages, "--source", p.work / "feed")
    expect("a C# program calls the packed library", lines(p.dotnet(user, "run", "--no-build")), ["True"])


def errors_and_warnings(p: Projects) -> None:
    """A diagnostic is MSBuild's own, at its file, line and column, a copybook's too, with the address of its page; the .NET properties for
    warnings rule it."""
    body = {"@books/body.cpy": "*> a comment\nmove 1 to nope.\n", "faulty.cob": ">>POP TURN\n>>DISPLAY \"SAID BY THE SOURCE\"\n" + program("faulty1", "copy body.", "display \"{0}\".")}
    at = p.cobol("faulty", EXE + FREE + "<CobolCopy>@books</CobolCopy>", files=body)
    error, warning = ("error", "COBOL1639", "@books/body.cpy", 2, 11), ("warning", "COBOL2297", "faulty.cob", 1, 1)
    said = p.dotnet(at, "build", "-bl:faulty.binlog", fails=True)
    expect("a build with a fault in a copybook", sorted(diagnostics(said, at)), [error, warning])
    expect("the next build says it again", sorted(diagnostics(p.dotnet(at, "build", fails=True), at)), [error, warning])
    (at / "@books/body.cpy").write_text("continue.\n", encoding="utf-8", newline="\n")
    said = p.dotnet(at, "build")
    expect("a warning alone", diagnostics(said, at), [warning])
    if "SAID BY THE SOURCE" not in said:
        raise NotProven(f"a build does not show what a DISPLAY directive says:\n{said}")
    promoted = ("error", *warning[1:])
    for given, wanted in (("TreatWarningsAsErrors=true", [promoted]), ("WarningsAsErrors=COBOL2297", [promoted]), ("NoWarn=COBOL2297", []),
                          ("TreatWarningsAsErrors=true;WarningsNotAsErrors=COBOL2297;NoWarn=COBOL9999", [warning, ("warning", "COBOLSDK06", "faulty.cobproj", 0, 0)])):
        (at / "bin").exists() and shutil.rmtree(at / "bin")
        said = p.dotnet(at, "build", *(f"-p:{one}" for one in given.split(";")), fails=wanted == [promoted])
        expect(f"with {given}", diagnostics(said, at), wanted)
        expect(f"with {given} there is an assembly", (at / "bin/Debug/net11.0/faulty.dll").is_file(), wanted != [promoted])
    expect("a name CobolSuppress does not know", diagnostics(p.dotnet(at, "build", "-p:CobolSuppress=COBOL9999", fails=True), at), [("error", "COBOLSDK05", "faulty.cobproj", 0, 0)])
    # A compiler that says it succeeded and wrote nothing has failed, and what the one before wrote is not taken for its work.
    p.dotnet(at, "build")
    silent = p.csharp("silent", "", "return 0;")
    p.dotnet(silent, "build", "-p:AssemblyName=cobol")
    (at / "bin").exists() and shutil.rmtree(at / "bin")
    said = p.dotnet(at, "build", f"-p:CobolCompilerPath={silent / 'bin/Debug/net11.0/cobol.dll'}", fails=True)
    expect("a compiler that writes no report", diagnostics(said, at), [("error", "COBOLSDK05", "faulty.cobproj", 0, 0)])
    if "wrote no report" not in said:
        raise NotProven(f"the error does not say what is wrong:\n{said}")
    expect("there is an assembly", (at / "bin/Debug/net11.0/faulty.dll").exists(), False)
    compiles(p, at, "after a compiler that wrote no report", True)


def compiles(p: Projects, at: Path, what: str, wanted: bool, *arguments: str, environment: dict[str, str] | None = None) -> None:
    """Build the project in `at`: it must compile, or have nothing to compile."""
    before = report(at).stat().st_mtime_ns if report(at).is_file() else 0
    p.dotnet(at, "build", *arguments, *(["--no-restore"] if before else []), environment=environment)
    expect(f"{what}: compiled", report(at).stat().st_mtime_ns != before, wanted)


def repository(p: Projects) -> None:
    """The assemblies of a repository directory are inputs: one that changes, one that is gone, and one that comes to be in a directory searched before."""
    def function(picture: str) -> str:
        return f"identification division.\nfunction-id. f1.\ndata division.\nlinkage section.\n01 r pic {picture}.\nprocedure division returning r.\nmove 7 to r.\nend function f1.\n"

    made = p.cobol("f1", FREE, files={"f1.cob": function("9")})
    p.dotnet(made, "build")
    at = p.cobol("asks", EXE + FREE + "<CobolRepository>early;late</CobolRepository>", files={"asks.cob": program("asks1", "display f1.", repository="function f1")})
    for folder in ("early", "late"):
        (at / folder).mkdir()
    shutil.copy(made / "obj/Debug/net11.0/f1.dll", at / "late")
    compiles(p, at, "the first build", True)
    compiles(p, at, "nothing changed", False)
    os.utime(at / "late/f1.dll")
    compiles(p, at, "the same assembly written again", False)
    def printed() -> list[str]:
        shutil.copy(at / "late/f1.dll", at / "bin/Debug/net11.0")
        return lines(p.dotnet(at, "run", "--no-build"))

    expect("the function's one digit", printed(), ["7"])
    (made / "f1.cob").write_text(function("9(4)"), encoding="utf-8", newline="\n")
    # The new assembly is compared with the one it replaces, once.
    expect("another signature", [d[:3] for d in diagnostics(p.dotnet(made, "build"), made)], [("warning", "COBOL5969", "f1.cob")])
    compiles(p, made, "the new signature unchanged", False)
    shutil.copy(made / "obj/Debug/net11.0/f1.dll", at / "late")
    os.utime(at / "late/f1.dll", (946684800, 946684800))
    compiles(p, at, "the function's assembly changed for one of an older time", True)
    expect("the function's four digits", printed(), ["0007"])
    shutil.copy(made / "obj/Debug/net11.0/f1.dll", at / "early")
    compiles(p, at, "an assembly searched before", True)
    for folder in ("early", "late"):
        (at / folder / "f1.dll").unlink()
    expect("the assemblies gone", [d[:2] for d in diagnostics(p.dotnet(at, "build", fails=True), at)], [("error", "COBOL5962")])

    # An assembly of the project's own file name in a repository directory is another project's.
    named = p.cobol("tax", FREE + "<CobolRepository>rates</CobolRepository>", files={"tax.cob": program("tax1", "display f1.", repository="function f1")})
    (named / "rates").mkdir()
    shutil.copy(made / "obj/Debug/net11.0/f1.dll", named / "rates")
    p.write({"other-tax/tax.cobproj": (named / "tax.cobproj").read_text(encoding="utf-8").replace("rates", "."), "other-tax/tax.cob": program("tax2", "continue.")})
    p.dotnet(p.work / "other-tax", "build")
    beside = p.work / "other-tax/obj/Debug/net11.0/tax.dll"
    compiles(p, named, "the project", True)
    shutil.copy(beside, named / "rates")
    compiles(p, named, "an assembly of the project's name there", True)
    p.write({"other-tax/tax.cob": program("tax2", "display \"CHANGED\".")})
    p.dotnet(p.work / "other-tax", "build")
    shutil.copy(beside, named / "rates")
    compiles(p, named, "that assembly changed", True)
    (named / "rates/tax.dll").unlink()
    compiles(p, named, "that assembly gone", True)
    compiles(p, named, "nothing changed", False)

    # Two projects whose one output folder is the repository of both: each finds the other's assembly there, and then nothing changes.
    shared = FREE + "<OutDir>../both/</OutDir><CobolRepository>../both</CobolRepository>"
    (p.work / "both").mkdir()
    one, other = (p.cobol(name, shared, files={f"{name}.cob": program(f"{name}1", *body, repository="function f1")}) for name, body in (("one", ["display f1."]), ("other", ["display f1."])))
    shutil.copy(made / "obj/Debug/net11.0/f1.dll", p.work / "both")
    for project in (one, other, one, other):
        p.dotnet(project, "build")
    compiles(p, one, "a project that shares its output folder", False)
    compiles(p, other, "the other project", False)


def listing(p: Projects) -> None:
    """A listing is made again when it is gone; one that two configurations write is the last one's, and neither compiles for it. Clean removes that file and no
    other of the user, though the folder's name reads as another one's in MSBuild's own writing."""
    at = p.cobol("listed", FREE + "<CobolListingOutput>list%252020/listed</CobolListingOutput>", files={"listed.cob": program("listed1", "continue."), "list 20/listed.lst": "mine"})
    made = at / "list%2020/listed.lst"
    compiles(p, at, "the first build", True)
    made.unlink()
    compiles(p, at, "the listing gone", True)
    p.dotnet(at, "build", "-c", "Release")
    compiles(p, at, "the listing of the other configuration", False)
    compiles(p, at, "a listing of another name", True, "-p:CobolListingOutput=other")
    expect("the files it wrote before and does not write now", made.exists(), True)   # the other configuration's
    compiles(p, at, "no listing", True, "-p:CobolListingOutput=")
    expect("the listing no build writes", (at / "other.lst").exists(), False)
    # A file the compilation reads now stands where the last one wrote its listing.
    books = p.cobol("moved", FREE + "<CobolListingOutput>books/item</CobolListingOutput><CobolCopy>books</CobolCopy>", files={"moved.cob": program("moved1", "continue.")})
    p.dotnet(books, "build")
    p.write({"moved/books/item.lst": "continue.\n", "moved/moved.cob": program("moved1", "copy \"item.lst\".")})
    refused = p.dotnet(books, "build", fails=True)
    if "is the library text" not in refused:
        raise NotProven(f"the build does not refuse to write over a copybook:\n{refused}")
    expect("the copybook", (books / "books/item.lst").read_text(encoding="utf-8"), "continue.\n")
    p.dotnet(books, "build", "-p:CobolListingOutput=lists/item")
    expect("the copybook, read", (books / "books/item.lst").read_text(encoding="utf-8"), "continue.\n")
    p.dotnet(at, "build", "-p:CobolListingOutput=mine")
    (at / "mine.lst").write_text("mine", encoding="utf-8", newline="\n")
    p.dotnet(at, "clean")
    expect("a file of the user in the listing's place, after clean", ((at / "mine.lst").read_text(encoding="utf-8"), made.exists()), ("mine", True))
    p.dotnet(at, "clean", "-c", "Release")
    expect("the listing after clean", (made.exists(), (at / "list 20/listed.lst").read_text(encoding="utf-8")), (False, "mine"))


def single_file(p: Projects) -> None:
    """A program published as a single file runs alone, and finds the programs of the projects it references; so does a C# program that has the runtime
    library alone."""
    p.cobol("called", FREE, files={"called.cob": program("called1", "display \"CALLED\".")})
    at = p.cobol("bundled", EXE + FREE, "<ProjectReference Include=\"../called/called.cobproj\" />", {"bundled.cob": program("bundled1", "call \"called1\".", "display \"BACK\".")})
    alone = p.cobol("alone", EXE, files={"alone.cob": FIXED_HELLO})
    csharp = p.csharp("sharp", f"<PackageReference Include=\"WiseOwl.COBOL.Runtime\" Version=\"{p.version}\" />",
                      "System.Console.WriteLine(typeof(WiseOwl.Cobol.Runtime.Control.RunUnit).Name);")
    machine = "arm64" if platform.machine().lower() in ("arm64", "aarch64") else "x64"
    for project, beside, printed in ((alone, set(), ["Hello from COBOL"]), (csharp, set(), ["RunUnit"]), (at, {"called.dll"}, ["CALLED", "BACK"])):
        # The analyzer of a C# single file is a package of Microsoft's, which the proof's one source does not have.
        p.dotnet(project, "publish", "-r", f"{'win' if os.name == 'nt' else 'osx' if sys.platform == 'darwin' else 'linux'}-{machine}", "--self-contained", "false",
                 "-p:PublishSingleFile=true", "-p:DisableTransitiveFrameworkReferenceDownloads=true", "-p:EnableSingleFileAnalyzer=false", "-o", project / "out")
        program_file = f"{project.name}.exe" if os.name == "nt" else project.name
        expect(f"the published folder of {project.name}", {f for f in files(project / "out") if not f.endswith(".pdb")}, {program_file} | beside)
        done = subprocess.run([str(project / "out" / program_file)], env=p.environment, capture_output=True, text=True)
        expect(f"the single file {project.name} prints", (done.returncode, lines(done.stdout)), (0, printed))


def framework(p: Projects) -> None:
    """NuGet refuses the runtime library to a project of an older .NET, on which no COBOL program starts."""
    old = p.cobol("older", EXE + "<TargetFramework>net10.0</TargetFramework>", files={"older.cob": FIXED_HELLO})
    sharp = p.csharp("oldsharp", f"<PackageReference Include=\"WiseOwl.COBOL.Runtime\" Version=\"{p.version}\" />", "return 0;")
    p.write({"oldsharp/oldsharp.csproj": (sharp / "oldsharp.csproj").read_text(encoding="utf-8").replace("net11.0", "net10.0")})
    for project in (old, sharp):
        said = p.dotnet(project, "restore", fails=True)
        if "error NU1202: Package WiseOwl.COBOL.Runtime" not in said:
            raise NotProven(f"the restore of {project.name} does not say that the package is for another framework:\n{said}")


def up_to_date(p: Projects) -> None:
    """Nothing is compiled when nothing changed, and every copybook, option and variable the compilation depends on makes it compile again."""
    at = p.cobol("steps", FREE + "<CobolCopy>first;second</CobolCopy>", files={
        "steps.cob": ">>DEFINE PROOF-VALUE AS PARAMETER\n" + program("steps1", "display n.", data="data division.\nworking-storage section.\ncopy item."),
        "second/item.cpy": "01 n pic 9.\n"})
    (at / "first").mkdir()
    compiles(p, at, "the first build", True)
    compiles(p, at, "nothing changed", False)
    (at / "second/item.cpy").write_text("01 n pic 99.\n", encoding="utf-8", newline="\n")
    compiles(p, at, "a copybook changed", True)
    (at / "first/item.cpy").write_text("01 n pic 999.\n", encoding="utf-8", newline="\n")
    compiles(p, at, "a copybook that now comes first", True)
    compiles(p, at, "another option", True, "-p:CobolNumericDisplay=digits")
    compiles(p, at, "the option gone and a variable the source reads", True, environment={"PROOF-VALUE": "7"})
    compiles(p, at, "the variable gone", True)
    compiles(p, at, "nothing changed at the end", False)
    (at / "more.rsp").write_text("--numeric-display decimal", encoding="utf-8", newline="\n")
    compiles(p, at, "a response file", True, "-p:CobolAdditionalOptions=@more.rsp")
    compiles(p, at, "the response file unchanged", False, "-p:CobolAdditionalOptions=@more.rsp")
    (at / "more.rsp").write_text("--numeric-display digits", encoding="utf-8", newline="\n")
    compiles(p, at, "the response file changed", True, "-p:CobolAdditionalOptions=@more.rsp")


def project_changes(p: Projects) -> None:
    """A source more or less, a change in a referenced project and a clean make the project compile again."""
    p.cobol("base1", FREE, files={"base1.cob": program("base1", "display \"B\".")})
    at = p.cobol("above", FREE, "<ProjectReference Include=\"../base1/base1.cobproj\" />", {"above.cob": program("above1", "continue.")})
    compiles(p, at, "the first build", True)
    (at / "more.cob").write_text(program("more1", "continue."), encoding="utf-8", newline="\n")
    compiles(p, at, "a further source", True)
    (at / "more.cob").unlink()
    compiles(p, at, "the source gone", True)
    (p.work / "base1/base1.cob").write_text(program("base1", "display \"C\"."), encoding="utf-8", newline="\n")
    compiles(p, at, "a referenced project changed", True)
    p.dotnet(at, "clean")
    compiles(p, at, "after a clean", True)


def design_time(p: Projects) -> None:
    """What an editor asks of a project compiles nothing and writes no output, and the project tells it its sources; a repository's
    properties for C# projects do no harm."""
    at = p.cobol("edited", EXE, files={"edited.cob": FIXED_HELLO.replace("STOP RUN", "FAULT")})
    p.write({"edited/Directory.Build.props": f"<Project><Import Project=\"../Directory.Build.props\" /><PropertyGroup><ImplicitUsings>enable</ImplicitUsings><Nullable>enable</Nullable>"
                                             "<GenerateDocumentationFile>true</GenerateDocumentationFile><DebugType>embedded</DebugType></PropertyGroup></Project>\n"})
    p.dotnet(at, "restore")
    before = files(at)
    asked = json.loads(p.dotnet(at, "msbuild", "-p:DesignTimeBuild=true", "-p:SkipCompilerExecution=true", "-p:ProvideCommandLineArgs=true", "-p:BuildingInsideVisualStudio=true",
                                "-t:ResolveAssemblyReferencesDesignTime;ResolveProjectReferencesDesignTime;CompileDesignTime", "-getItem:Compile", "-getProperty:Language"))
    expect("the project's sources", [i["Identity"] for i in asked["Items"]["Compile"]], ["edited.cob"])
    expect("its language", asked["Properties"]["Language"], "COBOL")
    expect("a design-time build writes", {f for f in files(at) - before if not f.endswith(".cache")}, set())
    (at / "edited.cob").write_text(FIXED_HELLO, encoding="utf-8", newline="\n")
    expect("and the project runs", lines(p.dotnet(at, "run")), ["Hello from COBOL"])


def templates(p: Projects) -> None:
    """dotnet new makes the two projects, and they build."""
    package = p.packages / f"{TEMPLATES}.{p.version}.nupkg"
    p.dotnet(p.work, "new", "install", package)
    p.dotnet(p.work, "new", "cobol-console", "-o", "fresh")
    expect("the console template's program prints", lines(p.dotnet(p.work / "fresh", "run")), ["Hello from COBOL"])
    p.dotnet(p.work, "new", "cobol-library", "-o", "freshlib")
    p.dotnet(p.work / "freshlib", "build")


def manual(p: Projects) -> None:
    """The examples of the manual's page print what the page says."""
    text = MANUAL.read_text(encoding="utf-8")
    versions = set(re.findall(rf"{re.escape(SDK)}/([0-9][^\"]*)\"", text)) | set(re.findall(rf"\"{re.escape(SDK)}\": \"([^\"]+)\"", text)) | set(re.findall(rf"{re.escape(TEMPLATES)}@(\S+)", text))
    expect("the page's version of the SDK", versions, {p.version})
    blocks = re.findall(r"```(\w+)([^\n]*)\n(.*?)```", text, re.S)
    project = next(b for k, _, b in blocks if k == "xml" and SDK in b)
    outputs = [b for _, title, b in blocks if title.strip() == 'title="Output"']
    p.write({"hello/hello.cobproj": project, "hello/hello.cob": next(b for k, _, b in blocks if k == "cobol")})
    expect("the first project prints", lines(p.dotnet(p.work / "hello", "run")), lines(outputs[0]))
    named = {f"shop/{name}": body for name, body in re.findall(r"^`(\w+/[\w.]+)`:\n\n```[^\n]+\n(.*?)```", text, re.S | re.M)}
    expect("the solution's files", len(named), 6)
    p.write(named)
    shop = p.work / "shop"
    p.dotnet(shop, "new", "sln", "-n", "shop")
    p.dotnet(shop, "sln", "add", "addtax/addtax.cobproj", "invoice/invoice.cobproj", "web/web.csproj")
    p.dotnet(shop, "build")
    printed = [ln for name in ("invoice", "web") for ln in lines(p.dotnet(shop, "run", "--no-build", "--project", name))]
    expect("the solution's programs print", printed, [ln for output in outputs[1:] for ln in lines(output)])


#: Every proof, by the name --only takes.
PROOFS: dict[str, Callable[[Projects], None]] = {f.__name__.replace("_", "-"): f for f in (
    one_program, several_sources, main_program, options, compatibility, statement, references, further_assemblies, packed, errors_and_warnings, up_to_date, project_changes, repository, listing, single_file, framework, design_time, templates, manual)}


def prove(work: Path, packages: Path, version: str, compiler: Path | None = None, only: list[str] | None = None) -> None:
    """Runs the proofs `only` names, or all, side by side, each in a folder of its own under `work`; NotProven names the first that fails."""
    environment = proof_environment(work)
    chosen = {name: PROOFS[name] for name in only or PROOFS}

    def one(name: str) -> str | None:
        start = time.monotonic()
        try:
            chosen[name](Projects(work / name, packages, version, environment, compiler))
        except NotProven as e:
            return f"{name}: {e}"
        print(f"  MSBuild, {name}: proven in {time.monotonic() - start:.0f} s", flush=True)
        return None

    # The packages are fetched once, before the proofs ask for them all at the same time.
    first = Projects(work / "restored", packages, version, environment, compiler)
    first.dotnet(first.cobol("restored", EXE, files={"restored.cob": FIXED_HELLO}), "restore")
    with ThreadPoolExecutor(max_workers=max(2, min(6, os.cpu_count() or 2))) as pool:
        failed = [f for f in pool.map(one, chosen) if f]
    if failed:
        raise NotProven("\n".join(failed))


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--packages", type=Path, required=True, metavar="DIR", help="the directory of the packages")
    ap.add_argument("--compiler", type=Path, metavar="COBOL.DLL", help="compile with this compiler, not the package's")
    ap.add_argument("--only", action="append", choices=list(PROOFS), help="a proof to run (repeatable; default: all)")
    ap.add_argument("--keep", action="store_true", help="keep the run's directory and print it")
    a = ap.parse_args()
    found = [m[1] for f in a.packages.glob(f"{SDK}.*.nupkg") if (m := re.fullmatch(re.escape(SDK) + r"\.(\d.*)\.nupkg", f.name))]
    if len(found) != 1:
        ap.error(f"{a.packages} holds {len(found)} packages {SDK}, not one")
    with tempfile.TemporaryDirectory(prefix="cobol-msbuild-", delete=not a.keep, ignore_cleanup_errors=True) as work:
        if a.keep:
            print(f"kept: {work}")
        try:
            prove(Path(work).resolve(), a.packages.resolve(), found[0], a.compiler.resolve() if a.compiler else None, a.only)
        except NotProven as e:
            print(f"=== MSBUILD: NOT PROVEN: {e} ===")
            return 1
    print(f"=== MSBUILD: PROVEN on {sys.platform}, version {found[0]} ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
