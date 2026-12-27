---
title: Release notes
description: Where the release notes of each WiseOwl COBOL version live and what they hold.
sidebar:
  order: 6
---

<!-- before the first release -->
No version of the compiler has been released yet, so there are no release notes to read. Each release will add a section
to this page, newest first, headed with the version and its date.
<!-- end -->
<!-- from the first release
Each release adds a section to this page, newest first, headed with the version and its date.

## 1.0.0-preview.1

The first public version. It is a preview: a later one may change an option, a diagnostic or the interface between a compiled
program and the runtime library, so compile your programs again when you install a new version. The
[edition matrix](../reference/editions/) says what each edition of the standard has, and the conformance statement what
this compiler does with it.
-->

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
