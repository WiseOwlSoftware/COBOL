---
title: Building with MSBuild
description: COBOL projects for the .NET SDK, with dotnet build, run, publish, pack and test, several sources in a project, references between COBOL and C# projects, and a property for every compiler option.
sidebar:
  order: 3
---

A COBOL project is a file `name.cobproj` that names the project SDK `WiseOwl.COBOL.Sdk`. The .NET SDK builds it as it builds a
C# project: `dotnet build`, `run`, `publish`, `pack`, `clean`, `watch` and `test` work, and so do solutions and references between
projects. The build fetches the compiler and the runtime library from NuGet, so the `cobol` command need not be installed.

You need the .NET 11 SDK, on Windows or Linux.

## A first project

Save this as `hello.cobproj` in a folder of its own:

```xml
<Project Sdk="WiseOwl.COBOL.Sdk/1.0.0-preview.3">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
  </PropertyGroup>
</Project>
```

and this beside it as `hello.cob`:

```cobol title="hello.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "Hello from COBOL"
           STOP RUN.
```

```bash
dotnet run
```

```text title="Output"
Hello from COBOL
```

The program is in `bin/Debug/net11.0/`. The number after the slash is the version of the SDK package, and the compiler and the
runtime library are used at the same version. To state it once for many projects, leave it out of the project files and write it in
`global.json`:

```json title="global.json"
{ "msbuild-sdks": { "WiseOwl.COBOL.Sdk": "1.0.0-preview.3" } }
```

The package `WiseOwl.COBOL.Templates` makes such projects:

```bash
dotnet new install WiseOwl.COBOL.Templates@1.0.0-preview.3
dotnet new cobol-console -o hello
dotnet new cobol-library -o taxes
```

## Sources and the main program

Every `.cob` and `.cbl` file, in capital or small letters, in the project's folder and its subfolders is compiled, all into one assembly
([Several sources](../user-guide/command-line/#several-sources) says how they work together). To choose the files yourself, set
`EnableDefaultCompileItems` to `false` and list them as `Compile` items.

A project is a library unless `OutputType` is `Exe`. The program that an `Exe` starts is

1. the one whose `PROGRAM-ID` the property `StartupObject` names;
2. else, when the project has one source, the first program in it;
3. else the first program of the source named as the project is, `payroll.cob` in `payroll.cobproj`.

If none of these gives one, the build stops with the error COBOLSDK03.

The sources may name each other in their `REPOSITORY` paragraphs in any order, in a circle too.

## COBOL and C# together

This solution has a COBOL library, a COBOL program that calls it and a C# program that calls it:

```text
shop/
  addtax/addtax.cobproj   addtax/addtax.cob
  invoice/invoice.cobproj invoice/invoice.cob
  web/web.csproj          web/Program.cs
```

`addtax/addtax.cobproj`:

```xml
<Project Sdk="WiseOwl.COBOL.Sdk/1.0.0-preview.3">
</Project>
```

`addtax/addtax.cob`:

```cobol title="addtax.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTAX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  AMOUNT      PIC 9(6)V99.
       01  RATE        PIC V999.
       01  TOTAL       PIC 9(6)V99.
       PROCEDURE DIVISION USING BY VALUE AMOUNT RATE RETURNING TOTAL.
           COMPUTE TOTAL ROUNDED = AMOUNT * (1 + RATE)
           GOBACK.
       END PROGRAM ADDTAX.
```

`invoice/invoice.cobproj`:

```xml
<Project Sdk="WiseOwl.COBOL.Sdk/1.0.0-preview.3">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
  </PropertyGroup>
  <ItemGroup>
    <ProjectReference Include="../addtax/addtax.cobproj" />
  </ItemGroup>
</Project>
```

`invoice/invoice.cob`:

```cobol title="invoice.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOICE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADDTAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NET         PIC 9(6)V99 VALUE 100.
       01  TAX-RATE    PIC V999 VALUE 0.08.
       01  GROSS       PIC 9(6)V99.
       PROCEDURE DIVISION.
           CALL ADDTAX USING NET TAX-RATE RETURNING GROSS
           DISPLAY "Total " GROSS
           STOP RUN.
```

It prints

```text title="Output"
Total 000108.00
```

`web/web.csproj`:

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
  </PropertyGroup>
  <ItemGroup>
    <ProjectReference Include="../addtax/addtax.cobproj" />
  </ItemGroup>
</Project>
```

`web/Program.cs`:

```csharp title="Program.cs"
using WiseOwl.Cobol.Runtime.Control;

RunUnit.Run(_ =>
{
    decimal total = Cobol.addtax.ADDTAX.Call(100.00m, 0.08m);
    System.Console.WriteLine(total);
});
```

It prints

```text title="Output"
108.00
```

These commands make the solution, build it and run both programs:

```bash
dotnet new sln -n shop
dotnet sln add addtax/addtax.cobproj invoice/invoice.cobproj web/web.csproj
dotnet build
dotnet run --project invoice
dotnet run --project web
```

- A **COBOL project that references another project or package** finds its programs, functions, classes and interfaces through the
  `REPOSITORY` paragraph, and a `CALL` with a literal or an identifier finds its programs at run time.
- A **C# project that references a COBOL project** calls its programs as [.NET interoperability](../dotnet-interop/) describes. The
  namespace is `Cobol.` and the project's assembly name. The runtime library comes with the reference. A test project is a C# project
  that does the same.
- `dotnet pack` makes a NuGet package of a COBOL library, which names the runtime library as its dependency.
- A program **published as a single file** (`PublishSingleFile`) has the COBOL assemblies it references beside it, because a `CALL` looks for
  programs in the application's folder. Deploy them with it.
- With **central package management** the SDK uses the runtime library at its own version, whatever `Directory.Packages.props` says of it.
  Give a C# project that names `WiseOwl.COBOL.Runtime` itself the same version there.

## Compiler options

Each option of the [`cobol` command](../reference/command-line/) that says how a program is compiled is a property. Its name is
`Cobol` and the option's name without hyphens, and it takes the values the option takes. A list is separated by semicolons,
and a semicolon that belongs to a name is written `%3B`.

| Property | Option |
|---|---|
| `CobolStd` | `--std`, the edition: `85`, `2002`, `2014` or `2023` |
| `CobolSourceFormat` | `--source-format`: `fixed`, `free` or `auto` |
| `CobolCopy` | `--copy`, the folders of the copybooks (a list) |
| `CobolPermissive`, `CobolStrict` | `--permissive`, `--strict`: which [source outside the standard](../user-guide/editions/#source-outside-the-standard) is accepted; not both |
| `CobolCompat` | `--compat`: `none` or `gnucobol`, for [programs written for GnuCOBOL](../migrating/#programs-written-for-gnucobol); not with `CobolStrict` |
| `CobolBackend` | `--backend` |
| `CobolSignEncoding`, `CobolNumericDisplay` | `--sign-encoding` (`ibm`, or `ascii` where `CobolCompat` is `gnucobol`), `--numeric-display` |
| `CobolSuppress` | `--suppress` (a list) |
| `CobolFlagExtensions`, `CobolConformanceChecking` | `--flag-extensions`, `--conformance-checking` |
| `CobolListing`, `CobolListingOutput`, `CobolListingFormat`, `CobolListingSections`, `CobolListingPageLength`, `CobolListingPageWidth` | the [listing](../user-guide/listing/) options; without `CobolListingOutput` the listing is in `obj/` |
| `CobolRepository`, `CobolRepositoryUpdate`, `CobolRepositoryCheck`, `CobolRepositoryDefinitions` | the [repository](../separately-compiled-units/) options |
| `CobolEmitCSharp`, `CobolTimings` | `--emit-csharp`, `--timings` |
| `CobolAdditionalOptions` | any further options, as they are written on a command line |

The parameters of a program or function that differ from those of the project's last build are the warning
[COBOL5969](../reference/diagnostics/cobol5969/), because what was compiled against the old ones has to be compiled again. Where warnings are errors, the build
fails until you run `dotnet clean` (`dotnet clean -c Release` for a release build), or name the code in `WarningsNotAsErrors`; `CobolRepositoryCheck` set to `false` stops the comparison.

Relative paths start from the project's folder. An option that is on or off takes `true` and `false` too, and one that takes no value
is given by `true`:

```xml
<PropertyGroup>
  <CobolStd>85</CobolStd>
  <CobolCopy>copybooks;../shared/copybooks</CobolCopy>
  <CobolListing>on</CobolListing>
</PropertyGroup>
```

Where .NET has a property for something, that one is used:

| Property | Effect |
|---|---|
| `OutputType` | `Exe` for a program, `Library` (the default) for programs that others call |
| `StartupObject` | the `PROGRAM-ID` of the main program |
| `NoWarn` | the diagnostic codes not to report; the C# and NuGet codes in it are not the compiler's. An unknown COBOL code here or in the next three is the warning COBOLSDK06, and an error in `CobolSuppress` |
| `TreatWarningsAsErrors`, `WarningsAsErrors`, `WarningsNotAsErrors` | which warnings are errors |
| `DebugType` | `none` leaves the `.pdb` file out of the output |
| `ConcurrentGarbageCollection` | `false` unless the project sets it, as in the runtime configuration the `cobol` command writes: with `true`, a recursion of many thousand activations takes longer |
| the item `RuntimeHostConfigurationOption` named `System.Runtime.TieredCompilation.CallCountingDelayMs` | `0` unless the project changes it, as in the runtime configuration the `cobol` command writes: .NET optimizes the code that runs often at once, not after a pause. `<RuntimeHostConfigurationOption Remove="System.Runtime.TieredCompilation.CallCountingDelayMs" />` gives the .NET default back |
| `AssemblyName` | the name of the assembly, and so of its .NET namespace |
| `Version`, `AssemblyVersion`, `FileVersion`, `InformationalVersion`, `Company`, `Product`, `Description`, `Copyright`, `NeutralLanguage` and the `AssemblyMetadata` items | what the assembly states of itself, by the .NET SDK's rules for a C# project; `GenerateAssemblyInfo` set to `false` leaves it out |
| `SignAssembly` with `AssemblyOriginatorKeyFile` | the assembly has the strong name of that key and is signed with it; `PublicSign` and `DelaySign` work too. The key is a file that `sn -k` writes, not a `.pfx` file or a key container |
| `EmbeddedResource` items | files the assembly carries, `.resx` files compiled, with the names they have in a C# project |

These properties of C# projects change nothing in a COBOL project:

- `Deterministic` and `PathMap`: the same sources always give the same assembly, and its symbols name them relative to their common folder.
- `Optimize`: there is one kind of code.
- `DebugType` with another value than `none`: the symbols are always a `.pdb` file of the portable format.
- `GenerateDocumentationFile`, `ProduceReferenceAssembly`, `DefineConstants`, `EmbedAllSources`, `LangVersion`, `Nullable`, `ImplicitUsings` and the
  settings of the analyzers: they concern the C# language or files that a COBOL compilation does not make.

`PlatformTarget` changes the start program alone, since the assembly runs on every platform: `x86` gives a 32-bit one, which needs the 32-bit .NET runtime.

`ApplicationIcon`, `ApplicationManifest` and `Win32Resource` cannot be put into a COBOL assembly, and the build warns with COBOLSDK04.

`CobolCompilerPath` names the `cobol.dll` of another compiler to build with.

## Errors and warnings

The compiler's diagnostics are the build's errors and warnings, with the file, line and column, those of a copybook too. An editor
that shows a help link for an error opens the code's page in the [diagnostics reference](../reference/diagnostics/). A build with an
error makes no assembly.

The SDK has errors of its own:

| Code | Meaning |
|---|---|
| COBOLSDK01 | the project has no COBOL source, or a source it lists is not there |
| COBOLSDK02 | the compiler is not there: run `dotnet restore`, or correct `CobolCompilerPath` |
| COBOLSDK03 | nothing says which program starts, no source defines one, or a property has a value that cannot be given to the compiler, such as `SignAssembly` without a key |
| COBOLSDK04 | a warning: the project states something a COBOL assembly has no place for, which is left out |
| COBOLSDK05 | the compiler does not take an option, or failed; the message holds what it printed |
| COBOLSDK06 | a warning: a property names a diagnostic this version of the compiler does not have |

## When a build compiles again

A build compiles when a source, a copybook, a response file named in `CobolAdditionalOptions`, a referenced assembly, an option or the compiler has changed, and when a copybook appears
in a folder that is searched before the one it was found in. The assemblies in the folders of the external repository count as well, by their content, and so does a listing that
was deleted. Configurations or target frameworks that write to one listing file leave the listing of the last one that compiled. When they compile at the same time, each waits up to two seconds for the other. Otherwise it is up to date and compiles nothing. An environment variable
that a `>>DEFINE ... AS PARAMETER` directive reads counts too. The clock does not: a program that uses `WHEN-COMPILED` keeps the time it
was last compiled.

`dotnet clean` removes everything the last compilation wrote, of the configuration that `-c` names (`Debug` without it); a file that has other content by now, such as a listing that another configuration wrote after it, stays. `dotnet watch` watches the sources and the copybooks they use.

## What is not tested

- Builds are tested on Windows and Linux, on x64 processors. On another platform the build uses the portable compiler package `WiseOwl.COBOL.any`,
  and that is not tested.
- Trimming (`PublishTrimmed`) and Native AOT (`PublishAot`) of COBOL programs are not tested.

## Visual Studio and Visual Studio Code

Visual Studio's MSBuild builds COBOL projects as the `dotnet` command does, alone and in solutions. `cobol vscode install` gives Visual Studio Code
the coloring of COBOL source ([its page](../user-guide/command-line/#vscode)). Neither editor completes COBOL as you type or shows an error before a build.
