      *>--- conformance-case
      *> id: move-binary-double-to-alphanumeric
      *> rules: [2014-SR-14.9.24.2-8, SR-14.9.25.3-8,
      *>    2002-SR-14.8.24.2-8]
      *> requires: [A.3-16]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-binary-double-to-alphanumeric-control
      *>---
      *> The leg of §2014:14.9.24.2 SR8, §2023:14.9.25.3 SR8: the
      *> sender is of usage BINARY-DOUBLE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-DOUBLE VALUE 1.
       01 X PIC X(8).
       01 N PIC 9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE B TO X.
           DISPLAY "DONE".
           STOP RUN.
