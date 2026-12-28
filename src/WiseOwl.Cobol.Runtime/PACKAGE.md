# Wise Owl COBOL runtime

`WiseOwl.COBOL.Runtime` is the library that programs compiled by the Wise Owl COBOL compiler run on. A .NET project that
calls a compiled COBOL program references this package and the program's assembly:

<!-- before the first release -->
This package is not on NuGet yet: the command that installs it works from the first release on.

<!-- end -->
```bash
dotnet add package WiseOwl.COBOL.Runtime --prerelease
```

```xml
<ItemGroup>
  <Reference Include="addtax.dll" />
</ItemGroup>
```

```csharp
using WiseOwl.Cobol.Runtime.Control;

RunUnit.Run(_ => Console.WriteLine(Cobol.addtax.ADDTAX.Call(100.00m, 0.08m)));
```

Use the version of the compiler that compiled the program (`cobol --version`). The two packages are always released
together, and a run unit refuses a program that was compiled for another version of the runtime's interface.

A program you compile and start with `dotnet` needs no package: the compiler writes the runtime library beside it.

The compiler is the .NET tool `WiseOwl.COBOL`. The manual's page on
[.NET interoperability](https://www.wiseowlsoftware.com/cobol/docs/next/dotnet-interop/) describes what crosses the
boundary between C# and COBOL. `LICENSE` in this package holds the terms of use, and `THIRD-PARTY-NOTICES.txt` the
notices of the data the library contains.
