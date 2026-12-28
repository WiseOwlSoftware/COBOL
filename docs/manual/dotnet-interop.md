---
title: .NET interoperability
description: Calling a Wise Owl COBOL program from C# or another .NET language, what crosses the boundary, what a call can throw, and what is not supported.
sidebar:
  order: 4
---

ISO/IEC 1989:2023 clause 4.2.3 says that when an implementation supports interaction with non-COBOL runtime modules, it
documents the languages and implementations supported, and section 14.2.3 general rule 13 requires it to specify the
restrictions and mechanisms for each supported language product. This page is that documentation.

## What is supported

- **Any .NET language can activate a Wise Owl COBOL program.** A COBOL program is a .NET assembly, and the compiler gives
  every program and user-defined function a public class that a .NET program calls like any static method. The examples
  here are C#.
- **A COBOL program cannot activate non-COBOL code.** A CALL resolves only Wise Owl COBOL programs, and so do a program
  pointer and `ADDRESS OF PROGRAM`. No call-convention other than COBOL exists, and CANCEL does not touch a non-COBOL
  module. A COBOL program that has to use a .NET library does so through the .NET host that calls it, which passes the
  results in as arguments.
- **No external items are shared.** The host and the COBOL program share only what a call passes: the USING arguments
  and the RETURNING item. Each run unit's EXTERNAL items are its own, and COBOL storage is invisible to the host.

These are the determinations for Annex A.1 items 13, 15, 141 and 167 in the conformance statement
(section 7).

## Calling a Wise Owl COBOL program from .NET

The shortest way is a COBOL project that the C# project references ([Building with MSBuild](../msbuild/#cobol-and-c-together)). To use an
assembly the `cobol` command compiled, reference the COBOL assembly and `WiseOwl.Cobol.Runtime.dll`, and deploy both beside your host. The compiler wrote a
copy of the runtime library next to the assembly it produced; use that copy, which is the one the program was built
against.

Every outermost program and every user-defined function has a public static class `Cobol.<assembly>.<NAME>`, where
`<assembly>` is the output file name without its extension and `<NAME>` is the name in the PROGRAM-ID or FUNCTION-ID paragraph, as the
source writes it (an `AS "literal"` phrase does not change it). A character that a C# name cannot hold becomes `_`, and a name that starts
with a digit gets a `_` before it: `Get-Rate` is `Get_Rate`, and `my-prog.dll` is `Cobol.my_prog`. The class has a method `Call` whose
parameters are the PROCEDURE DIVISION USING formals, and a program's class also has `Cancel()`.

Given `addtax.cob`:

```cobol title="addtax.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTAX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMOUNT   PIC 9(5)V99.
       01 RATE     PIC 9V99.
       01 TOTAL    PIC 9(6)V99.
       PROCEDURE DIVISION USING BY VALUE AMOUNT RATE
                          RETURNING TOTAL.
           COMPUTE TOTAL = AMOUNT + AMOUNT * RATE
           GOBACK.
       END PROGRAM ADDTAX.
```

compiled with `cobol addtax.cob -o addtax.dll`, a C# program calls it as:

```csharp title="Host.cs"
using System;
using WiseOwl.Cobol.Runtime.Control;

public static class Host
{
    public static void Main()
    {
        RunUnit.Run(_ =>
        {
            decimal total = Cobol.addtax.ADDTAX.Call(100.00m, 0.08m);
            Console.WriteLine(total);
        });
    }
}
```

It prints:

```text title="Output"
108.00
```

`Call` here is `public static decimal Call(decimal AMOUNT, decimal RATE)`: both formals are BY VALUE, and the RETURNING
item is the return value.

### How parameters and results are typed

| COBOL | .NET |
|---|---|
| a numeric item with no decimal places | `long`; `Int128` for an item of 19 digits or more; `UInt128` for an unsigned item that holds every value of 16 bytes, such as `PIC 9(25) COMP-5` |
| a numeric item with decimal places | `decimal` (the runtime's `CobolDec` beyond 28 digits or 28 places) |
| a floating-point item | its own CLR type |
| an alphanumeric, national, boolean or edited item | `string` |
| an index | `long` |
| a pointer | `ManagedPointer`, `ProgramPointer` or `FunctionPointer` |
| an object reference | the class's or the interface's .NET type ([Classes and interfaces](#classes-and-interfaces)) |
| a group | a nested record struct named `<group>_Record`, with `AsImage()` and `FromImage()` for its character image |

`RunUnit` and the pointer types are in the namespace `WiseOwl.Cobol.Runtime.Control`, and `CobolDec` is in
`WiseOwl.Cobol.Runtime.Values.Numeric`.

A group that holds a DYNAMIC LENGTH item or an OCCURS DYNAMIC table is a variable-length group: its dynamic-length item is
a `string`, its table is an array as long as the table's current capacity, and the record has no image methods, because
its storage has no single image (ISO/IEC 1989:2023 sections 8.5.1.9.1 and 8.5.1.10.3).

How a parameter is passed:

- BY REFERENCE is a C# `ref` parameter. The program works on storage of the formal's description, and the variable
  receives its content when the call ends.
- BY VALUE is a plain parameter.
- An OPTIONAL formal is a nullable parameter, and `null` passes OMITTED.
- The RETURNING item is the return value.

Each value is landed in the formal as a COBOL COMPUTE, SET or MOVE lands it (section 14.2.3 general rules 9 and 10), and
a value that would lose anything on the way in is refused before the program runs (see below).

### Run units

Run your calls inside `RunUnit.Run(ru => { ... })`, which begins a run unit and ends it, closing its files, when the body
returns. A call made outside it joins the run unit current for your execution context. Every call crosses the same
boundary a COBOL CALL crosses: the program keeps one WORKING-STORAGE per run unit until you call `Cancel()`, recursion is
refused unless the program is RECURSIVE, and an INITIAL program is initialized on each call. [Run units and STOP
RUN](../user-guide/run-units/) describes what a `STOP RUN` in the program does to the host.

### What a call can throw

| Exception | When |
|---|---|
| `ArgumentException`, before the program runs | a value would lose anything on the way in (a digit at either end, a sign, or characters beyond the item's length, which is the subclass `ArgumentOutOfRangeException`); a non-OPTIONAL parameter is `null`; you pass one variable to two `ref` parameters whose COBOL descriptions differ (to two parameters of one description, the program gets one storage for both) |
| `CobolCallException`, with the exception-name in `EcName` | the program cannot be activated, or a condition propagates out of it. A CALL inside the program that finds no program to activate, and has no ON EXCEPTION phrase, reaches the host this way too: the run unit has not ended then, and its files stay open until `RunUnit.Run` ends |
| `RunUnitEndedException` | the program executes `STOP RUN`, or a fatal condition ends the run unit; the run unit's files are closed and your process continues. For a fatal condition the message names it, and the COBOL statement with its source file and line when the program's `.pdb` file is deployed |
| `FormatException` | the program leaves a numeric item holding characters that are not a number of its description; that variable is left as it was |

A program that cannot be located, because its assembly is missing, does not load, is of another runtime version or fails
while it registers, is an EC-PROGRAM-NOT-FOUND condition that names the reason.

A program compiled against a different signature than the one it is called with is detected at run time only when it
enables EC-PROGRAM-ARG-MISMATCH checking (`>>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON`); otherwise it reads the
arguments through its own description.

## Classes and interfaces

A COBOL class is a public .NET class, and an INTERFACE-ID is a public .NET interface. Both are in the namespace `Cobol.<assembly>` under the name in
the CLASS-ID or INTERFACE-ID paragraph, spelled as a program's name is.

- **An interface extends the interfaces its INHERITS clause names.** With `INTERFACE-ID. SAVINGS INHERITS FROM ACCOUNT.`, a C# program calls the
  methods of `ACCOUNT` through a `SAVINGS`, and passes a `SAVINGS` where an `ACCOUNT` is asked for.
- **A class derives from its superclass and implements each interface its IMPLEMENTS clause names**, with every interface those inherit. The
  methods that run are those of the object's own class.
- **An object that a program returns** is typed by the description of the RETURNING item. For an item described with an interface, that is the
  interface. For an item described with a class that is FINAL, or with the ONLY phrase, it is the class. For one described with any other class, it is a helper
  interface the compiler makes for the class (`__CLASSIF_` and the class's name), which has only the methods that the class itself defines. Cast it
  to the class to use the inherited ones:
  `var account = (Cobol.bank.CHECKING)Cobol.bank.OPEN_ACCOUNT.Call();`.

Describe what a host receives with an interface where you can: the host then depends on the methods the interface lists and on no class.

Call the methods of an object inside `RunUnit.Run`, as you call a program.

## Trimmed and AOT applications

The host of a trimmed or native-AOT application references every COBOL assembly the run unit uses
and calls each one's `__CobolModule.EnsureRegistered()` before the first call. A program called by name from COBOL is
then found among the registered ones.

A COBOL program that calls another program by name finds it, when no host registered it, by loading the assembly that
carries it from the application directory: the file named after the program first, then any assembly there that lists
it. That loading is the runtime's one use of reflection, and it sits behind the feature switch
`WiseOwl.Cobol.Runtime.DynamicProbe`, which is on unless the application turns it off. An application whose host registers every
assembly turns it off in its project file, and a native-AOT application must:

```xml
<ItemGroup>
  <RuntimeHostConfigurationOption Include="WiseOwl.Cobol.Runtime.DynamicProbe" Value="false" Trim="true" />
</ItemGroup>
```

A CALL that nothing registered is then an EC-PROGRAM-NOT-FOUND condition saying the dynamic probe is disabled.

A trimmed application can also load a COBOL program that is chosen at run time. Leave the switch on, and tell the trimmer to keep what
an assembly beside the application may need:

```xml
<ItemGroup>
  <TrimmerRootAssembly Include="WiseOwl.Cobol.Runtime" />
  <TrimmerRootAssembly Include="System.Runtime" />
  <TrimmerRootAssembly Include="System.Private.CoreLib" />
  <TrimmerRootAssembly Include="System.Collections" />
  <TrimmerRootAssembly Include="System.Console" />
  <TrimmerRootAssembly Include="System.Linq" />
  <TrimmerRootAssembly Include="System.Memory" />
</ItemGroup>
```

The application becomes a few megabytes larger. The publish then gives warning IL2104, about `System.Private.CoreLib`, which you can
ignore. Without these items the program is not found, and the message says which assemblies to name. A COBOL class that uses other .NET assemblies
needs an item for each of them too.

## Publish the application

`dotnet publish` of the host project copies the COBOL assembly and the runtime library with the host. This command makes one
executable file that needs no .NET installation on the machine it runs on:

```bash
dotnet publish -r win-x64 --self-contained -p:PublishSingleFile=true
```

A COBOL program that the host does not reference, but that another COBOL program calls by name, is not part of the publish. Add a
`Reference` item for its assembly, or copy the assembly beside the executable.

A compiled program with no host needs no publish step: copy the files that
[the compiler wrote](../getting-started/#what-the-compiler-produced). [Deployment](../deployment/) has the rest: the project of a host, schedulers,
containers and upgrades.

## Building a host project

This section is about an assembly that the `cobol` command compiled. A host that references a COBOL project needs none of it.

The compiler builds a program against the framework's reference assemblies, the same ones an SDK project compiles
against, so the emitted assembly refers to `System.Runtime` and a host project references it like any other library: a
`Reference` item whose `HintPath` names the COBOL assembly, and one that names `WiseOwl.Cobol.Runtime.dll` beside it.
<!-- from the first release

Instead of the second reference, a project can take the runtime library from its NuGet package. Give the package the version of the compiler,
which `cobol --version` prints up to its `+`:

```xml
<ItemGroup>
  <PackageReference Include="WiseOwl.COBOL.Runtime" Version="1.0.0-preview.1" />
</ItemGroup>
```
-->

The compiler writes the C# it generated (`.g.cs`) beside the assembly, and an SDK project compiles every `.cs` file under its own
directory. When the COBOL output is in that directory, the host project compiles the program a second time: the build warns
CS0436, and with a COBOL main program it stops with CS0017, two entry points. Write the COBOL output to a directory outside the
host project, or leave the generated files out of the host's build:

```xml
<ItemGroup>
  <Compile Remove="**/*.g.cs" />
</ItemGroup>
```

## Interaction with other COBOL implementations

See [Migrating](../migrating/#interaction-between-cobol-implementations-clause-424).
