---
title: Separately compiled units and the repository
description: How a REPOSITORY paragraph finds a program or function compiled in another compilation, which assemblies are searched, and what the compiler reports.
sidebar:
  order: 5
---

ISO/IEC 1989:2023 section 8.13 defines the external repository: the information a compilation needs to activate
programs, functions and methods compiled elsewhere and to check that a call conforms to them. Section 12.3.8 lets a
REPOSITORY paragraph name such a unit. This page describes how Wise Owl COBOL keeps that information and finds it
(Annex A.1 item 66, the conformance statement's DOC-A.1-66).

## The repository is the compiled assembly

Every assembly `cobol` produces is the repository entry for every program, function and program or function prototype
it compiled. When your REPOSITORY paragraph names a program or function this compilation group does not define, the
compiler looks in the repository:

1. the `--repository DIR` directories, in the order given (by default, the output directory);
2. then the `--reference FILE.dll` assemblies, in the order given.

In a directory, the assembly named after the unit (`PAY.dll` for `PROGRAM PAY`) is read first; when it does not
publish the unit, every assembly of the directory is. The first entry found is used. The assembly being produced is
never searched, whether `--repository` holds it or `--reference` names it: its previous build is the information this compilation
updates, and the compilation replaces it. Every other assembly you name with `--reference` is a file the compilation reads, so no
output may be written over it (exit status 73).

`pay.cob` is a program compiled on its own:

```cobol title="pay.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AMOUNT PIC 9(7)V99.
       PROCEDURE DIVISION USING AMOUNT.
           DISPLAY AMOUNT
           GOBACK.
```

`caller.cob` names it in its REPOSITORY paragraph and calls it:

```cobol title="caller.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT PIC 9(7)V99 VALUE 1234.5.
       PROCEDURE DIVISION.
           CALL PAY USING AMOUNT
           STOP RUN.
```

Compile `pay.cob` first. `PAY.dll` in the output directory then gives the second compilation the signature of `PAY`:

```bash
cobol pay.cob -o PAY.dll
cobol caller.cob -o CALLER.dll
dotnet CALLER.dll
```

```text title="Output"
0001234.50
```

A program or function found in the repository is checked at compile time exactly as one defined in your compilation
group: the arguments of `CALL PAY USING AMOUNT` are compared with `PAY`'s formal parameters (ISO 14.8.2). At run time
the program is activated by name from the run unit's application directory, and because it was compiled elsewhere the
call is checked again when it is activated, if EC-PROGRAM-ARG-MISMATCH checking is enabled in both programs (ISO
14.9.4.4 general rule 3 d)): a callee rebuilt with another signature after its caller was compiled is found then.

All the assemblies of a run unit are built by one release of the compiler. An assembly built by a release that passes
arguments another way is refused at run time with a message that names the assembly and both versions: when a CALL or
a function reference activates a unit in it, and, for an assembly your program takes a class or an interface from,
before the program's first statement. Recompile the assembly.

The run unit's assemblies are found in the application directory, and that is the same directory for every form of application: one
started with `dotnet CALLER.dll`, a .NET application that references `CALLER.dll`, and a single-file executable. Put the assembly there and both its programs and its
classes are available. The application need not have been built with it.

A program can run without an assembly it takes a class from. It runs until a statement needs a method or a new object of
the class, or of a class that inherits from it; that statement raises EC-OO-METHOD, which a USE procedure can handle when checking
for it is on. With checking off, the run unit ends at the statement with a message that names the assembly, and so it does at a
SET statement that names the class, which has no exception condition for it. The same happens when the assembly is there but its
file is damaged, or when it was compiled again and no longer has the method as your program was compiled to use it: the method is gone,
or takes or returns items of another description. Another description is one that ISO 9.3.8.2.3 does not accept for a method that overrides the first: another PICTURE, USAGE, SIGN or length, for example,
even when the size is the same. `PIC XX` and `PIC X(2)` are one description, and so are two group items of the same length. A method that has moved to another class of the inheritance chain is found where it is now.
Statements that do not need what changed run as before.

An assembly that was compiled again can differ in ways for which there is no exception condition. When a class no longer inherits from a class or
implements an interface that your program uses it by, the run unit ends at the statement that uses it so. When the class itself is gone, or cannot be loaded because
its superclass or a method it overrides has become FINAL, a program that names it ends the run unit before the first of its statements;
when a CALL activates the program, the CALL raises EC-PROGRAM-NOT-FOUND. In each case the message names the class and its assembly. Recompile the
program to use the new version.

A file can be damaged so that .NET loads it and finds the damage only in the code of one method. The run unit ends when that code is to be executed, with a message that says that the file of a deployed module is damaged; no exception condition is raised.

## Units compiled at different editions

A run unit may mix units compiled with different `--std` values. Two rules decide every case.

- **Data is described the same at every edition.** The description of an item, the identity of a type, a class or an interface, and the name of a method do not depend
  on the edition of the unit that states them. A strongly typed group described in a unit compiled at 2002 is the type that the same description is in a unit compiled at 2023.
- **A statement follows the edition of the unit that contains it.** Where the editions differ in what a statement does, the unit that contains the statement decides, and
  the unit it activates does not. An `INVOKE` through a universal object reference (`USAGE OBJECT REFERENCE`), for example, that gives a method too few arguments finds no
  method when the program is compiled at 2014 or 2023, and raises EC-OO-METHOD; compiled at 2002 it finds the method by its name, does not conform to it, and ends the run
  unit. The edition of the class makes no difference.

A clause that only one edition compares follows the second rule too: two bit items that differ in the ALIGNED clause are described differently at every edition, and only a
statement in a unit compiled at 2023 asks for the difference.

One combination is refused. A class that inherits from several superclasses can need a copy of one of them, compiled again from the definition that `--repository-definitions on`
publishes. The copy has to be the class its module published, so the two are compiled at the same edition and with the same options; COBOL9468 says so when they are not.

## A class named BASE

ISO 16.1 supplies a class BASE. A class of your own with that name takes its place: a specifier `CLASS BASE` names the class BASE of the compilation group, else the one
a repository assembly publishes, else the standard class. A program therefore means the same class whether its units are compiled together or apart. `CLASS B AS "WiseOwl.Cobol.Runtime.BASE"`
names the standard class whatever else is there. Externalized names that begin with `WiseOwl.Cobol.Runtime.` belong to the standard class and its interfaces, and a CLASS-ID
or INTERFACE-ID that takes one is an error (COBOL1794).

## Projects

In a [project](../msbuild/) that `dotnet build` builds, the search space is the assemblies of its project and package references. The build
orders the projects, and compiles a project again when an assembly it references has changed.

## The order of definitions

A specifier that names a definition that follows the REPOSITORY paragraph in the same compilation group is not
satisfied by it (ISO 12.3.8.3 syntax rule 14: "specified previously"); write a program prototype definition of it
ahead of every other unit, or compile it apart.

## Options

| Option | Effect |
|---|---|
| `--repository <DIR>` | A repository directory, searched in order (repeatable). Default: the output directory. |
| `--reference <FILE.dll>` | An assembly searched after the directories, in order (repeatable). |
| `--repository-update <on\|off>` | `on` (default) records this compilation's signatures in the assembly it produces; `off` produces an assembly other compilations cannot bind against (it can still be called by name at run time). |
| `--repository-check <on\|off>` | `on` (default) warns when a program, function, prototype, class or interface compiled here differs in signature, or in being a program, a function, a class or an interface, from the previous build of the same output or from any entry of the same name in the repository; `off` does not compare. |

## What the compiler reports

| Code | Severity | When |
|---|---|---|
| COBOL5962 | error | A specifier names a program, function, class or interface that neither the compilation group nor the repository holds; the message lists every place searched. |
| COBOL5963 | warning | A later entry in the search order publishes the same name from another build with a different signature; the first is used. Also given when two different assemblies of one directory publish the program or function and neither file is named after it, because a run unit that finds both there takes neither. |
| COBOL5964 | error | The file named after the unit is not a readable .NET assembly. |
| COBOL5965 | error | An entry's repository record is malformed or exceeds the reader's limits. |
| COBOL5966 | error | An entry describes a parameter the compiler cannot rebuild. |
| COBOL5967 | error | An entry was written for another repository schema, runtime interface version or call ABI; recompile it. |
| COBOL5968 | error | The entry was compiled with `--repository-update off`. |
| COBOL5969 | warning | A unit compiled here differs in signature from the previous build of the output or from another entry of its name, or that entry is another type of unit (a program where a function is compiled here); callers compiled against that entry must be recompiled. |
| COBOL5970 | error | A `--repository` directory or `--reference` file does not exist. |
| COBOL5971 | error | An entry's parameter is an object reference to a class or interface this compilation group does not have. |
| COBOL9467 | error | A class that inherits from several classes needs a copy of an imported one, and that class's module was compiled without `--repository-definitions on`. Recompile the module with the option, or compile the classes in one group. |
| COBOL9468 | error | The definition that the module of the imported class carries does not compile in this compilation as it did in its own: another edition, option or directive is in force at the INHERITS clause, or a class of its REPOSITORY paragraph names another class here. Compile the subclass at the same edition, with the same options and directives. |
| COBOL5972 | warning | The previous build of the output was written for another schema, runtime interface version or call ABI, so it is not compared. |

A REPOSITORY entry names its unit by one rule, whether it is a `PROGRAM`, `FUNCTION`, `CLASS` or `INTERFACE` entry. For
`FUNCTION F`, the compiler looks for these in order:

1. the function externalized `F`, in the compilation group and then in the repository;
2. the function whose own name is `F` (a definition `FUNCTION-ID. F AS "G"`, or a prototype), in the group or in the
   repository. When functions with different externalized names have the name `F`, nothing says which one is meant:
   COBOL1508 refuses the entry and lists the literals to choose from, such as `FUNCTION F AS "G"`.

An entry with a literal, `FUNCTION F AS "X"`, is satisfied by the function externalized `X` alone; when there is none,
COBOL5962 refuses it even if a function named `F` exists. When the externalized name selects one unit and a different
unit has the word as its name, the externalized name is used and COBOL2969 names both (the conformance statement's D-R3).

A `CLASS` or `INTERFACE` entry is looked for among the parameterized definitions and the others together, and an `EXPANDS`
phrase and every other reference use the one definition it names.
