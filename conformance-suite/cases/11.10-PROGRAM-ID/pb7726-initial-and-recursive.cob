      *>--- conformance-case
      *> id: pb7726-initial-and-recursive
      *> rules: [2002-FMT-11.9.1, FMT-11.10.2, 2014-FMT-11.10.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7726_conforming_twins
      *> source-format: fixed
      *>---
      *> The definition format of the PROGRAM-ID paragraph
      *> (§2002:11.9.1, §2014:11.10.1, §2023:11.10.2) prints INITIAL
      *> and RECURSIVE as the alternatives of one brace, so a program
      *> is one or the other.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. PB7726A IS INITIAL RECURSIVE PROGRAM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END".
           STOP RUN.
