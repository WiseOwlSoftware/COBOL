---
title: Deployment
description: Which files a compiled COBOL program needs, how to run it on Windows and Linux, under a scheduler or in a container, and how to upgrade the runtime library.
sidebar:
  order: 6
---

A compiled program is a .NET assembly. You deploy it as files in a directory: nothing is registered on the machine, and the machine does
not need the compiler.

## The files a program needs

| File | Needed |
|---|---|
| the program's assembly, `orders.dll` | yes |
| `orders.runtimeconfig.json` | yes, for a main program: `dotnet` reads it to find .NET 11. It also turns the concurrent garbage collection of .NET off, with which a deep recursion of programs, functions or methods takes longer, and lets .NET optimize the code that runs often at once. On a machine with one processor, a program that ends within a second can take a few tenths of a second longer for it; `"System.Runtime.TieredCompilation.CallCountingDelayMs": 100` in the file gives the .NET default back |
| `WiseOwl.Cobol.Runtime.dll` | yes, one copy in the directory, for the platform of the machine |
| the assembly of every other COBOL program, function or class the program uses | yes; see [Separately compiled units](../separately-compiled-units/) |
| `orders.pdb` | no, but the report of an abnormal end names the source line only when the file is there |
| `orders.g.cs` | no |
| `LICENSE`, `NOTICE` and `THIRD-PARTY-NOTICES.txt` from the compiler's directory | yes, when you give the program to others: they are the runtime library's, and make no claim on your program |

**The platform.** The compiler puts the runtime library for its own platform beside the program. The program's assembly runs on every
platform; the runtime library does not. To compile on Windows and run on Linux, replace `WiseOwl.Cobol.Runtime.dll` by the file of that
name in the compiler's directory `ReadyToRun/linux-x64`; for the other direction, take the one in `ReadyToRun/win-x64`. With the wrong
library the program ends at once with a .NET exception: `System.BadImageFormatException` for the Windows library on Linux,
`System.IO.FileNotFoundException` for the Linux library on Windows.

## With the .NET runtime on the machine

Install the .NET 11 runtime on the machine and start the program with `dotnet`:

```bash
dotnet /opt/orders/orders.dll
```

The program uses the newest .NET 11 update installed. It does not start where only .NET 12 or later is installed, unless you allow that
with [`DOTNET_ROLL_FORWARD`](https://learn.microsoft.com/dotnet/core/versions/selection).

The runtime library takes the form of a locale's dates and times from the language data of the operating system, which is ICU on Linux.
.NET can run without that data, in its invariant mode. A program then writes dates and times in the form of the root locale, `06/10/2026`.
A function that names a locale, such as `FUNCTION LOCALE-DATE(DATE-TEXT, SPANISH)`, does the same while checking for EC-LOCALE is off; with
checking on it raises EC-LOCALE-INVALID. A default locale in `WISEOWL_COBOL_USER_LOCALE` or `WISEOWL_COBOL_SYSTEM_LOCALE` that is not
available, such as `de-DE` in this mode, ends the program with status 1. Comparisons and sorts by a locale do not need the data.

## Without a .NET installation

A small C# program that calls the COBOL program can be published as one executable, which holds .NET, the runtime library and the
program. This is the COBOL program, compiled with `cobol orders.cob -o ../lib/orders.dll`:

```cobol title="orders.cob" edition=2023 format=fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDERS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ORDER-LOG ASSIGN TO "orders.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS LOG-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD ORDER-LOG.
       01 LOG-LINE PIC X(20).
       WORKING-STORAGE SECTION.
       01 LOG-STATUS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT ORDER-LOG
           IF LOG-STATUS NOT = "00"
               DISPLAY "orders.txt: I-O status " LOG-STATUS
               STOP RUN WITH ERROR STATUS 8
           END-IF
           MOVE "one order" TO LOG-LINE
           WRITE LOG-LINE
           CLOSE ORDER-LOG
           DISPLAY "written"
           STOP RUN.
```

`Host.cs` runs it and ends with its exit status:

```csharp title="Host.cs"
using System;
using WiseOwl.Cobol.Runtime.Control;

public static class Host
{
    public static int Main()
    {
        try
        {
            RunUnit.Run(_ => Cobol.orders.ORDERS.Call());
            return 0;
        }
        catch (RunUnitEndedException ended)
        {
            if (ended.Abnormal)
                Console.Error.WriteLine(ended.Message);
            return (int)ended.ExitStatus;
        }
    }
}
```

```text title="Output"
written
```

`orders-app.csproj` is in the same directory as `Host.cs`, outside the directory of the COBOL output:

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net11.0</TargetFramework>
  </PropertyGroup>
  <ItemGroup>
    <Reference Include="orders" HintPath="../lib/orders.dll" />
    <Reference Include="WiseOwl.Cobol.Runtime" HintPath="../lib/WiseOwl.Cobol.Runtime.dll" />
  </ItemGroup>
</Project>
```

This needs the .NET 11 SDK. Publish for Windows with the first command, for Linux with the second:

```bash
dotnet publish -r win-x64 --self-contained -p:PublishSingleFile=true
dotnet publish -r linux-x64 --self-contained -p:PublishSingleFile=true
```

The result is `orders-app.exe` or `orders-app`, about 85 MB, with `.pdb` files that you may leave out. To publish for the other
platform, put that platform's runtime library into `../lib` first; the compiler of C# then warns CS8012, and the executable works all
the same. On Linux, a file copied from Windows needs `chmod +x orders-app`.

Leave out `-p:PublishSingleFile=true` to get a directory of files. Leave out `--self-contained` as well for a host that uses the .NET
installed on the machine.

**Trimming and Native AOT.** Both work when the host references every COBOL assembly of the run unit and registers it. A trimmed
application can also load a program that is found by its name at run time; a Native AOT one cannot. [.NET interoperability](../dotnet-interop/#trimmed-and-aot-applications) shows
the settings and the call.

## Data files and rights

- A relative file name in an ASSIGN clause is relative to the current directory of the process, not to the program's directory. Start
  the program in its data directory.
- The program needs the right to read its own directory. It writes nothing there.
- It needs the right to read or write each data file it uses. To create a file, and to use a file under APPLY COMMIT, it also needs the right to create files in the
  file's directory: a COMMIT keeps a hidden directory there ([Transactions](../user-guide/files/#transactions)). When access to the file is refused, the I-O status of the OPEN is `37`. When nothing can be
  made beside it, COMMIT gives `30`, and so does an OPEN under APPLY COMMIT that creates or replaces the file.
- Do not delete a directory whose name begins with `.wolk-`, and back up data files when no program uses them. After a program was killed, such a directory can hold committed records.
- A large SORT writes temporary files to the temporary directory of the machine. `WISEOWL_COBOL_SORT_TMPDIR` names another one.
- On Linux the umask of the process decides who can read a file the program creates.

## Settings

A program has no configuration file of its own. [Environment variables](../user-guide/environment-variables/) change how it runs: the
locale, the memory of a SORT, the size of the terminal, the trace of the I-O statuses. Set them for the process that starts the
program. None is required.

## Under a scheduler

A program writes DISPLAY output to standard output and error reports to standard error, and its exit status says how it ended: 0 for a
normal end, 1 for an abnormal one, and any other value from `STOP RUN WITH ERROR STATUS n`
([Run units](../user-guide/run-units/#a-program-run-on-its-own)). Give the scheduler the full path of `dotnet`, and set the current
directory.

**Windows Task Scheduler,** in PowerShell:

```powershell
$action = New-ScheduledTaskAction -Execute "$env:ProgramFiles\dotnet\dotnet.exe" `
    -Argument 'C:\apps\orders\orders.dll' -WorkingDirectory 'D:\data\orders'
$trigger = New-ScheduledTaskTrigger -Daily -At 6am
Register-ScheduledTask -TaskName 'Orders' -Action $action -Trigger $trigger
```

After a run, `(Get-ScheduledTaskInfo -TaskName 'Orders').LastTaskResult` is its exit status. Task Scheduler does not keep the output of
a program; a program that must leave a record writes it to a file.

**systemd,** in `/etc/systemd/system/orders.service`:

```ini
[Unit]
Description=Orders batch

[Service]
Type=oneshot
User=orders
WorkingDirectory=/var/lib/orders
Environment=WISEOWL_COBOL_SORT_TMPDIR=/var/tmp
ExecStart=/usr/bin/dotnet /opt/orders/orders.dll
```

`systemctl start orders.service` runs it. An exit status other than 0 makes the unit fail, and `journalctl -u orders.service` shows what
the program wrote. A timer unit of the same name starts it by the clock.

**cron:**

```text
0 6 * * * cd /var/lib/orders && /usr/bin/dotnet /opt/orders/orders.dll >> orders.log 2>&1
```

**Stopping a program.** On Linux SIGTERM, which `kill` and `systemctl stop` send, ends the program. A shell shows status 143; systemd shows
the signal (`Result=signal`, `status=15/TERM`). SIGHUP, which a closed session sends, ends it the same way with status 129.
The records the program has written stay in its files, and a terminal it was using gets its colors, cursor, echo and line editing back.
SIGKILL (`kill -9`) ends the program at once: the records in its buffers are lost, and the terminal stays as it is.
[Files](../user-guide/files/#when-a-record-is-in-the-file) says when a record is in the file.

A compiled program is not a Windows service by itself. A .NET service can call it, with one `RunUnit.Run` for each piece of work.

## In a container

A container needs the files above with the Linux runtime library, and an image that has the .NET 11 runtime, such as
`mcr.microsoft.com/dotnet/runtime:11.0`. Its command is `dotnet` and the path of the program. Make the data directory a volume and the
working directory, and give the user of the container the right to create files in it when the program creates any. Choose an image with
ICU when the program writes dates or times in the form of a locale, or when a variable names its default locale: small images, such as
the `alpine` ones, leave ICU out and run .NET in its invariant mode.

## Upgrade the runtime library

A new compiler comes with its own runtime library. The library has an interface version, which is not the version of the compiler, and
each compiled program records the one it was compiled with. PowerShell shows the interface version of a library:

```powershell
[Reflection.AssemblyName]::GetAssemblyName("$PWD\WiseOwl.Cobol.Runtime.dll").Version
```

| The library in the program's directory has | What happens |
|---|---|
| the interface version the program was compiled with | the program runs |
| a later one with the same first number | the program runs |
| one with a greater first number | the run unit ends with status 1. The message names both interface versions and says to compile the program again |
| an earlier one | .NET does not load the library for the main program: a `System.IO.FileNotFoundException` names the version it needs |

A CALL of a program that cannot run with the library raises EC-PROGRAM-NOT-FOUND, and the message gives the reason.

To upgrade:

1. Compile every program of the directory again with the new compiler, into a new directory. All programs of a run unit use one library.
2. Run your tests in the new directory.
3. Stop the programs and put the new directory in the place of the old one. Keep the old one until the new one has proved itself.

To take a corrected runtime library with the same interface version, replace that one file while no program is running. An update of
.NET 11 needs no new compile.
