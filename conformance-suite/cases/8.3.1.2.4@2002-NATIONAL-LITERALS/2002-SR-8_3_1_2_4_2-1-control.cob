      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_4_2-1-control
      *> rules: [2002-SR-8.3.1.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_4_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(2).
       PROCEDURE DIVISION.
           MOVE N"A" TO W.
           DISPLAY "OK".
           STOP RUN.
