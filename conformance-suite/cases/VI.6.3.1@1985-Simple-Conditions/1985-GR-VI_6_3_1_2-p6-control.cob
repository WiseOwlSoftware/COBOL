      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_2-p6-control
      *> rules: [1985-GR-VI.6.3.1.2-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_6_3_1_2-p6: the item tested is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10YC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U3 PIC 9(3) VALUE 123.
       01  X3 PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P1.
           IF X3 IS ALPHABETIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
