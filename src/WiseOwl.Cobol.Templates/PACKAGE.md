# Wise Owl COBOL project templates

COBOL projects for `dotnet new`. You need the .NET 11 SDK, on Windows or Linux.

```bash
dotnet new install WiseOwl.COBOL.Templates
dotnet new cobol-console -o hello
cd hello
dotnet run
```

- `cobol-console` makes a program that runs.
- `cobol-library` makes a program that C# and COBOL projects call.

Each project names the MSBuild SDK `WiseOwl.COBOL.Sdk`, which fetches the compiler. The manual's page on
[building with MSBuild](https://www.wiseowlsoftware.com/cobol/docs/next/msbuild/) describes the projects.

What Wise Owl COBOL does where the standard leaves the choice to the implementor is in its
[conformance statement](https://github.com/WiseOwlSoftware/COBOL/tree/main/docs/conformance), which the compiler's package holds too, as
`docs/CONFORMANCE.md`.

`LICENSE` in this package holds the terms of use.
