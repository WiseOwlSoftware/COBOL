# Wise Owl COBOL

`WiseOwl.COBOL` is a COBOL compiler for .NET. It installs the command `cobol`, which compiles standard COBOL
(ISO/IEC 1989: the editions of 1985, 2002, 2014 and 2023) to .NET assemblies.

## Install

You need the .NET 11 SDK, on Windows or Linux.

<!-- before the first release -->
This package is not on NuGet yet: the command that installs it works from the first release on.

<!-- end -->
```bash
dotnet tool install -g WiseOwl.COBOL --prerelease
cobol --version
```

The compiler is precompiled for Windows x64 and Linux x64, the two platforms it is tested on. On any other platform the
tool installs the portable compiler, which starts more slowly and is not tested there.

## Compile and run a program

Save this as `hello.cob`. The program text stands in columns 8 to 72.

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "Hello from COBOL"
           STOP RUN.
```

```bash
cobol hello.cob -o hello.dll
dotnet hello.dll
```

`cobol hello.cob --run` compiles and runs in one step, `--std 85` selects an edition, and `cobol --help` lists every
option. `cobol --explain COBOL1639` prints the manual's page of a diagnostic.

`cobol vscode install` adds syntax coloring of COBOL source to Visual Studio Code.

## Call a COBOL program from C#

A compiled program is an ordinary .NET assembly. Add the package `WiseOwl.COBOL.Runtime`, at the version of the compiler,
to the project that calls it. The manual's page on
[.NET interoperability](https://www.wiseowlsoftware.com/cobol/docs/next/dotnet-interop/) shows how.

## Documentation

- The [user manual](https://www.wiseowlsoftware.com/cobol/docs/next/).
- The conformance statement, `docs/CONFORMANCE.md` in this package: every choice the standard leaves to the implementor.
- `LICENSE` in this package holds the terms of use, and `THIRD-PARTY-NOTICES.txt` the notices of the libraries and data
  the compiler contains.
