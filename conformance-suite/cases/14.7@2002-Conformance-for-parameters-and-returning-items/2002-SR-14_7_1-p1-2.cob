      *>--- conformance-case
      *> id: 2002-SR-14_7_1-p1-2
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_7_1-p1-2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): the number of
      *> arguments shall equal the number of formal parameters, except
      *> for trailing OPTIONAL parameters that are omitted. One argument
      *> for two formals, neither OPTIONAL. The control writes OPTIONAL
      *> for the second. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
<<         CALL "SUBP" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X Y.
           DISPLAY X
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
