      *>--- conformance-case
      *> id: 1985-SR-IV_2_1_2-p2-control
      *> rules: [1985-SR-IV.2.1.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_2_1_2-p2: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R06OMIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "0".
       PROCEDURE DIVISION.
       M.
           MOVE 1 TO X.
           DISPLAY "X=" X.
           STOP RUN.
