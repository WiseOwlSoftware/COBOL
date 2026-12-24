      *>--- conformance-case
      *> id: pb7833-function-literal-names-nothing
      *> rules: [SR-12.3.8.3-10, 2014-SR-12.3.7.2-10,
      *>    2002-SR-12.2.7.2-10]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb7833-function-literal-names-nothing-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR10 (§2014:12.3.7.2,
      *> §2002:12.2.7.2, where the literal is literal-3): "Literal-5,
      *> if specified, or function-prototype-name-1, if literal-5 is
      *> not specified, shall be one of the following" and the list is
      *> of functions. The specifier writes the literal "NOSUCH", which
      *> names no function, so it is refused; the word PB7833F1 names
      *> the function ahead of it, and is not the name the rule asks
      *> about.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7833F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION PB7833F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         FUNCTION PB7833F1 AS "NOSUCH".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M1.
