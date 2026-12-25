      *>--- conformance-case
      *> id: argument-count-more-than-formals
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: argument-count-more-than-formals-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): the number of
      *> arguments shall equal the number of formal parameters, except
      *> for trailing OPTIONAL parameters that are omitted. Two
      *> arguments for one formal. The control passes one. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGMANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
<<         CALL "ARGMANYS" AS NESTED USING A A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGMANYS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
           DISPLAY X.
       END PROGRAM ARGMANYS.
       END PROGRAM ARGMANY.
