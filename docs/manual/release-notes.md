---
title: Release notes
description: Where the release notes of each Wise Owl COBOL version live and what they hold.
sidebar:
  order: 8
---

Each release adds a section to this page, newest first, headed with the version and its date.

## 1.0.0-preview.3 (2026-12-31)

### Changed

- Reading and writing a sequential file that other programs may share is much faster. In COBOL-85 every sequential file is open to other
  programs unless it says otherwise, so this is where it shows most: a test program that writes and reads back a large file takes 2.7
  seconds on Windows, where it took 23, and 1.8 seconds on Linux, where it took 16. Compile your programs again to get it.
- A program compiled with an earlier preview is refused a sequential file while a program compiled with this version has it open for
  sharing. The [files page](../user-guide/files/) has the I-O statuses. Compile the programs that share a file with one version.
- At COBOL-2023, a TURN directive or a USE statement that names an exception of the VALIDATE statement (EC-VALIDATE and the names below
  it) draws the warning for an obsolete element, COBOL0903.
- An error in an exception-name of a USE statement is reported at the name, not at the heading of the section.
- The message for an internal compiler error says where to report it.
- The icon of the packages is the final one.

### Fixed

- Two COBOL-85 programs that added records to one sequential file and closed it at the same moment could write at the same place, and
  records that had been written with the I-O status '00' were lost. Both earlier previews have this fault. If your programs share a file
  in this way, install this version and compile them again.
- `OPEN EXTEND` of a file that another program is adding records to no longer answers '39' when it meets a record that is only half
  written.
- `INITIALIZE ... ALL TO VALUE` and `INITIALIZE ... FUNCTION-POINTER TO VALUE` set a function-pointer to NULL, as they do every other
  pointer. They left its old address.
- `SET pointer TO ENTRY identifier` refuses an item that cannot hold a program-name, COBOL0869. It accepted numeric, floating-point and
  pointer items.
- A function-pointer whose TO phrase names an undeclared function, and FUNCTION LENGTH of a group with a refused table, draw one message
  and not two.

### Removed

- The diagnostics numbered 1503 and 1505. No program drew the first, and the second only followed another error.

### Known limitations

- A record that a COBOL-85 program writes to a shared sequential file can be lost when another connection to the file has a transaction
  open at the program's CLOSE (APPLY COMMIT, COBOL-2023) and then rolls it back. Do not let a COBOL-85 program write to a file that is under
  commit control elsewhere at the same time.
- A program that may write a shared sequential file but may not make files in its directory can add an empty line to a line sequential file,
  or leave binary zeros beside a transaction that rolls back, when another program writes at the same moment.
- File sharing has not been tried on macOS or on a network file system.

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
