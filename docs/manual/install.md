---
title: Install
description: What you need to run the cobol command and the programs it compiles, and how to check the installation.
sidebar:
  order: 1
---

<!-- before the first release -->
## Not released yet

Wise Owl COBOL is not released yet: no package of it is published, so there is no command that installs it. The compiler's source is
public at [github.com/WiseOwlSoftware/COBOL](https://github.com/WiseOwlSoftware/COBOL), and the README there says how to
build the compiler and run it from the build. It is open source under the Apache License 2.0, free to use for any purpose. [Building with MSBuild](../msbuild/) says how to
make the packages from the source and build COBOL projects with them.

## What you need

To compile and run COBOL programs you need the .NET 11 runtime on the machine, on Windows or Linux. The compiler
and every program it produces run on .NET 11, and `cobol --run` starts the program through the `dotnet` command, so
`dotnet` has to be on your `PATH`. The .NET 11 SDK includes the runtime.

<!-- end -->
<!-- from the first release
## What you need

Install the [.NET 11 SDK](https://dotnet.microsoft.com/download), on Windows or Linux. It installs the compiler, and it includes the
.NET 11 runtime, on which the compiler and every program it produces run. A machine that only runs compiled programs needs
the runtime alone.

The compiler is tested on Windows x64 and Linux x64, and is precompiled for them. On any other platform `dotnet`
installs a portable compiler, which starts more slowly and is not tested there.

## Install the compiler

Wise Owl COBOL is the .NET tool `WiseOwl.COBOL` on NuGet. The releases so far are previews, so ask for one:

```bash
dotnet tool install --global WiseOwl.COBOL --prerelease
```

This puts the command `cobol` on your `PATH`. If the shell does not find it, open a new one.

To install a newer version later, or to remove the compiler:

```bash
dotnet tool update --global WiseOwl.COBOL --prerelease
dotnet tool uninstall --global WiseOwl.COBOL
```

To give one project its own version of the compiler, install it as a local tool, without `--global`, in a folder with a
[tool manifest](https://learn.microsoft.com/dotnet/core/tools/local-tools-how-to-use), and run it as `dotnet cobol`.

A project that `dotnet build` builds needs no installed compiler: its project file names the version, and the build fetches it
([Building with MSBuild](../msbuild/)).

-->
## Check the install

Once the `cobol` command is installed, run:

```bash
cobol --version
cobol --help
```

`cobol --help` lists every option. If `cobol` prints its usage and `dotnet --list-runtimes` shows a
`Microsoft.NETCore.App 11.` line, the install is complete. Continue with [Getting started](../getting-started/).

For syntax coloring of COBOL source in Visual Studio Code, run `cobol vscode install` ([its page](../user-guide/command-line/#vscode)).

## What a compile deploys

Each compile writes the program's assembly, its debugging symbols (`.pdb`), its `.runtimeconfig.json` (a library, which has no main program, gets
none), a copy of the COBOL runtime library `WiseOwl.Cobol.Runtime.dll` and, under the default back end,
`--backend csharp`, the C# the compiler generated (`.g.cs`) beside the output file. On Windows and Linux x64 the
runtime library copied is the precompiled (ReadyToRun) image for that platform; on any other platform it is the
portable runtime. The set of files is everything a machine of the same platform with the .NET 11 runtime needs to run the program
([another platform](../getting-started/#what-the-compiler-produced) needs its own copy of the runtime library); the `.pdb` and
`.g.cs` files are for you, and the program runs without them.

The programs you compile are yours: the compiler's license makes no claim on them. The runtime library is under the Apache License
2.0, and it contains tables derived from Unicode data, whose license requires its notice with every copy. When you give a compiled
program to others, include `LICENSE`, `NOTICE` and `THIRD-PARTY-NOTICES.txt` from the compiler's directory.
