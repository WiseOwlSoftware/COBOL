      *>--- conformance-case
      *> id: argument-count-optional-formal-not-trailing
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: argument-count-optional-formal-not-trailing-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): the number of
      *> arguments equals the number of formal parameters "with the
      *> exception of trailing formal parameters that are specified
      *> with an OPTIONAL phrase" and omitted. X is OPTIONAL and Y, the
      *> trailing one, is not, so two arguments are required and the
      *> marked line has one. Fails if a compiler counts the formal
      *> parameters without OPTIONAL, wherever they stand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGOPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
<<         CALL "ARGOPTS" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGOPTS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL X Y.
           DISPLAY "CALLED".
       END PROGRAM ARGOPTS.
       END PROGRAM ARGOPT.
