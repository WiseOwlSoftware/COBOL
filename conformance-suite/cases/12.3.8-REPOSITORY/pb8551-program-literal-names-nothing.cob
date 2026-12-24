      *>--- conformance-case
      *> id: pb8551-program-literal-names-nothing
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb8551-program-literal-names-nothing-control
      *> source-format: fixed
      *>---
      *> kb/Work PB8551. §2023:12.3.8.3 SR14 (§2014:12.3.7.2,
      *> §2002:12.2.7.2, where the literal is literal-4):
      *> "Literal-3, if specified, or program-prototype-name-1, if
      *> literal-3 is not specified, shall be one of the
      *> following" and the list is of programs. The specifier
      *> writes the literal "NOSUCH", which names no program, so
      *> it is refused; the word PB8551P1 names the program ahead
      *> of it, and is not the name the rule asks about.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8551P1.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM PB8551P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8551M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM PB8551P1 AS "NOSUCH".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB8551M1.
