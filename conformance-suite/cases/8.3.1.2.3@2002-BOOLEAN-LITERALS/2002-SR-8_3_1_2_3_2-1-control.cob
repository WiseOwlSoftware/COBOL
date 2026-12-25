      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_3_2-1-control
      *> rules: [2002-SR-8.3.1.2.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_3_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
