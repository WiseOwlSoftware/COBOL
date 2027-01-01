---
title: Release notes
description: Where the release notes of each Wise Owl COBOL version live and what they hold.
sidebar:
  order: 8
---

Each release adds a section to this page, newest first, headed with the version and its date.

## 1.0.0-preview.3 (2026-12-31)

### Added

- Source that breaks a rule of the standard compiles where its meaning is clear: no space around a literal or an operator, `LABEL RECORD ARE`, a second
  period, a literal as the program-name or as an argument of CALL, a number of 32 to 38 digits, and more. Each place draws a warning that names the rule and says what the
  program does. See [Source outside the standard](../user-guide/editions/#source-outside-the-standard).
- `--permissive` also accepts eight forms that have a meaning but can hide a mistake, such as a statement after `GO TO` or a VALUE literal longer than its
  item. Without it they are errors.
- `--strict` refuses every use of something the standard does not have: a vendor extension, a broken rule, a removed construct. A program of the standard
  compiles under it. The project property is `CobolStrict`.
- `--compat gnucobol` is for programs whose data files GnuCOBOL wrote. It is `--permissive` with `ascii` as the default of `--sign-encoding`, so that the program reads the
  signed numbers in those files. The project property is `CobolCompat`. See
  [Programs written for GnuCOBOL](../migrating/#programs-written-for-gnucobol).

- More statements of Micro Focus, IBM Enterprise COBOL and GnuCOBOL compile, at every edition: DISPLAY and ACCEPT at a screen position
  (`DISPLAY "NAME" AT 0510`, `ACCEPT X LINE 5 COLUMN 10 WITH UPDATE`), `PERFORM FOREVER`, `CALL STATIC`, `CALL ... GIVING`, `CALL ... RETURNING OMITTED`,
  the register `SORT-RETURN`, `INSPECT ... TRAILING`, `EQUALS`, `SET ENVIRONMENT` and `$SET` lines. None reserves a word. See
  [Nonstandard extensions](../user-guide/editions/#nonstandard-extensions).

### Changed

- `CALL "P" USING BY CONTENT LENGTH OF X` passes the number converted to the description of the parameter, so a parameter `PIC 9(4)` receives it as one of
  `PIC S9(9) COMP-5` does.
- Reading and writing a sequential file that other programs may share is much faster. In COBOL-85 every sequential file is open to other
  programs unless it says otherwise, so this is where it shows most: a test program that writes and reads back a large file takes 2
  seconds on Windows, where it took 23, and 0.8 seconds on Linux, where it took 16. Compile your programs again to get it.
- Writing an indexed file is faster, and the more records the file has, the more it shows. A test program that writes and reads back 8,000
  records takes 0.5 seconds on Linux, where it took 1.6; with 32,000 records it takes 1.5 seconds, where it took 4.2. The files are the
  same as before.
- A compiled program reaches its full speed earlier, because .NET optimizes a method as soon as it has been called often. Most
  programs that run for half a second or longer gain. On a computer or in a container with one processor, a job of less than a second can take up to 0.4 seconds longer.
  It is the setting `System.Runtime.TieredCompilation.CallCountingDelayMs` in the program's `.runtimeconfig.json`: delete it there
  to have the default of .NET again. Compile your programs again to get it.
- A program compiled with an earlier preview is refused a sequential file while a program compiled with this version has it open for
  sharing. The [files page](../user-guide/files/) has the I-O statuses. Compile the programs that share a file with one version.
- The first WRITE of a transaction (APPLY COMMIT) can now get the I-O status '51', when a COBOL-85 program has records for the same file in
  its buffer. Give that WRITE a RETRY phrase, or repeat it: the COBOL-85 program sends its buffer at its next WRITE, or after about a tenth
  of a second when it is busy with something else, and the transaction can begin. A program that has the file by another name (a hard link)
  keeps no records in its buffer.
- The first WRITE of a transaction gets '51' as well while another kind of program, such as a backup, has locked the whole file.
- On macOS, a WRITE to a shared sequential file gives the I-O status '30' when the program may not make files in the file's directory.
  Nothing would keep its record from being lost there.
- While a COBOL-85 program has records for a shared sequential file in its buffer, another kind of program, such as a backup, that asks for
  a lock on the whole file is refused it.
- When another program has locked a whole shared file, and the lock file beside it cannot be made either, a WRITE tries for about half a
  second and then gives the I-O status '30'. Records that were already written with '00' are still sent.
- At COBOL-2023, a TURN directive or a USE statement that names an exception of the VALIDATE statement (EC-VALIDATE and the names below
  it) draws the warning for an obsolete element, COBOL0903.
- An error in an exception-name of a USE statement is reported at the name, not at the heading of the section.
- The message for an internal compiler error says where to report it.
- `--source-format auto` chooses the reference format far better. It no longer takes a fixed-form program for free form
  because a comment or a card tag runs past column 72, or a copybook for fixed form because its level numbers are
  indented. A source refused under `auto` now draws the warning COBOL9850, which says which format was chosen and why. So does
  a source that compiles as fixed form but has program text past column 72, which fixed form ignores.
- The icon of the packages is the final one.

### Fixed

- Records were lost in two cases when programs share a sequential file, though the program had been told I-O status '00'. Both earlier
  previews have both faults. If your programs share files, install this version and compile them again.
  - Two COBOL-85 programs that added records to one file and closed it at the same moment could write at the same place.
  - A record of a COBOL-85 program was removed when another program, with the file under APPLY COMMIT (COBOL-2023), executed ROLLBACK.
    So was a record of any program that opened the file through a hard link, or that may not make files in the file's directory.
- A program that was ended by SIGTERM, SIGHUP or Ctrl+C while it was writing a sequential file could lose the last records it had been told '00' for.
- On macOS, records could be lost when one program opened and closed a shared file again and again beside another one's ROLLBACK.
- A program no longer waits without end for a file that another kind of program, such as a backup, has locked as a whole.
- A program that may write a shared file but may not make files in its directory no longer adds an empty line to a line sequential file,
  or leaves binary zeros beside a transaction that rolls back.
- On Windows, no `.wolk-gone-` directory stays behind beside a shared file.
- `OPEN EXTEND` of a file that another program is adding records to no longer answers '39' when it meets a record that is only half
  written.
- `DIVIDE ... REMAINDER` stores the right digits when the remainder has 35 digits or more. It stored a value rounded to 34 digits. A program
  meets this only when an operand is a function with a long product, such as `FUNCTION ABS (A * B)`.
- An expression that has a value of 35 digits or more beside `FUNCTION NUMVAL` or `FUNCTION SQRT` keeps every digit: `A * B + FUNCTION
  NUMVAL (X) - A * B` is the value of NUMVAL. The long value was rounded to 34 digits. This is native arithmetic, the default; the standard
  arithmetic modes round as the standard says.
- `INITIALIZE ... ALL TO VALUE` and `INITIALIZE ... FUNCTION-POINTER TO VALUE` set a function-pointer to NULL, as they do every other
  pointer. They left its old address.
- `SET pointer TO ENTRY identifier` refuses an item that cannot hold a program-name, COBOL0869. It accepted numeric, floating-point and
  pointer items.
- A function-pointer whose TO phrase names an undeclared function, and FUNCTION LENGTH of a group with a refused table, draw one message
  and not two.

### Removed

- The diagnostics numbered 1503 and 1505. No program drew the first, and the second only followed another error.

### Known limitations

- When a program is killed inside a transaction (APPLY COMMIT), its changes are taken back when a program next uses the file by the same
  name. Records that another program added in the meantime through a hard link of the file are then removed too. Let all programs that share
  a file under APPLY COMMIT open it by the same name.
- On Windows, a CLOSE can give the I-O status '30' when another program, such as a backup, keeps the whole file locked for longer than
  about a second. The records in the buffer are then not in the file.
- File sharing has not been tried on macOS or on a network file system. macOS has no locks on parts of a file, and in a test of that
  case on Linux a ROLLBACK could remove a record of another program that closed and opened the file very often.

## 1.0.0-preview.2 (2026-12-29)

### Added

- Every package has an icon, and so has the extension for Visual Studio Code. The compiler and the runtime library are those of
  1.0.0-preview.1.

## 1.0.0-preview.1 (2026-12-29)

The first public version. It is a preview: a later one may change an option, a diagnostic or the interface between a compiled
program and the runtime library, so compile your programs again when you install a new version. The
[edition matrix](../reference/editions/) says what each edition of the standard has, and the conformance statement what
this compiler does with it.

## What a release's notes hold

A section uses these headings, and leaves out any that is empty:

| Heading | What goes under it |
|---|---|
| Added | a construct, option, diagnostic or runtime facility that is new |
| Changed | a behavior that now differs, with the clause of the standard or the conformance determination that required it |
| Fixed | a program that was refused, miscompiled or run wrongly and now is not, with the diagnostic or the wrong result it replaces |
| Removed | an option or behavior that is gone |
| Known limitations | what a user will meet and cannot yet avoid, for example a documented gap in the conformance statement |

A change to a diagnostic code, a command-line option or an exit status is always listed, because scripts depend on them.
A change in what the compiler accepts is listed with the edition it applies to.
