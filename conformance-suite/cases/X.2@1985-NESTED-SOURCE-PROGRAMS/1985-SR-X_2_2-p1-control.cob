      *>--- conformance-case
      *> id: 1985-SR-X_2_2-p1-control
      *> rules: [1985-SR-X.2.2-p1, 1985-SR-IV.5.2-p1,
      *>    1985-SR-VI.2.2-p1, 1985-SR-IV.7.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_2_2-p1: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X22-C.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "W=" W.
           STOP RUN.
