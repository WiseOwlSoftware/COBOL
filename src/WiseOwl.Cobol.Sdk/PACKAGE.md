# Wise Owl COBOL MSBuild SDK

`WiseOwl.COBOL.Sdk` builds COBOL projects with the .NET SDK. You need the .NET 11 SDK, on Windows or Linux, and nothing else:
the build fetches the compiler, `WiseOwl.COBOL`, and the runtime library, `WiseOwl.COBOL.Runtime`, at the version of this
package.

## A COBOL project

Save this as `hello.cobproj`:

```xml
<Project Sdk="WiseOwl.COBOL.Sdk/$version$">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
  </PropertyGroup>
</Project>
```

and this beside it as `hello.cob`. The program text stands in columns 8 to 72.

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "Hello from COBOL"
           STOP RUN.
```

```bash
dotnet run
```

`dotnet build`, `publish`, `pack`, `clean`, `watch` and `sln add` work as they do for a C# project. Every `.cob` and `.cbl`
file in the project's folders is compiled into one assembly. A project without `OutputType` is a library, whose programs a
C# or COBOL project calls through a `ProjectReference`.

## Options

A compiler option is a property whose name is `Cobol` and the option's name, with the values of the `cobol` command:

```xml
<CobolStd>2002</CobolStd>
<CobolSourceFormat>free</CobolSourceFormat>
<CobolCopy>copybooks;../shared</CobolCopy>
```

The manual's page on [building with MSBuild](https://www.wiseowlsoftware.com/cobol/docs/next/msbuild/) lists the properties,
and says which program starts and how COBOL and C# projects reference one another.

What Wise Owl COBOL does where the standard leaves the choice to the implementor is in its
[conformance statement](https://github.com/WiseOwlSoftware/COBOL/tree/main/docs/conformance), which the compiler's package holds too, as
`docs/CONFORMANCE.md`.

`LICENSE` in this package holds the terms of use, and `THIRD-PARTY-NOTICES.txt` the notices of the libraries and data the
compiler contains.
