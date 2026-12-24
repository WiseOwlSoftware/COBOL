---
title: Install
description: What you need to run the cobol command and the programs it compiles. The WiseOwl.COBOL package is not released yet.
sidebar:
  order: 1
---

## Not released yet

WiseOwl COBOL is not released yet. It will ship on NuGet as the .NET global tool `WiseOwl.COBOL`, which installs the
`cobol` command. This page will give the install command when the package is published.

## What you need

To compile and run COBOL programs you need the .NET 11 runtime on the machine, on Windows or Linux. The compiler
and every program it produces run on .NET 11, and `cobol --run` starts the program through the `dotnet` command, so
`dotnet` has to be on your `PATH`. The .NET 11 SDK includes the runtime.

## Check the install

Once the `cobol` command is installed, run:

```bash
cobol --version
cobol --help
```

`cobol --help` lists every option. If `cobol` prints its usage and `dotnet --list-runtimes` shows a
`Microsoft.NETCore.App 11.` line, the install is complete. Continue with [Getting started](../getting-started/).

## What a compile deploys

Each compile writes the program's assembly, its debugging symbols (`.pdb`), its `.runtimeconfig.json` (a library, which has no main program, gets
none), a copy of the COBOL runtime library `WiseOwl.Cobol.Runtime.dll` and, under the default back end (`auto`) or
`--backend csharp`, the C# the compiler generated (`.g.cs`) beside the output file. On Windows and Linux x64 the
runtime library copied is the precompiled (ReadyToRun) image for that platform; on any other platform it is the
portable runtime. The set of files is everything a machine of the same platform with the .NET 11 runtime needs to run the program
([another platform](../getting-started/#what-the-compiler-produced) needs its own copy of the runtime library); the `.pdb` and
`.g.cs` files are for you, and the program runs without them.

The runtime library contains tables derived from Unicode data, whose licence requires its notice with every copy. When you
give a compiled program to others, include `THIRD-PARTY-NOTICES.txt` from the compiler's directory.
