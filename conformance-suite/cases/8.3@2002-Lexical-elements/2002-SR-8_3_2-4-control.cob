      *>--- conformance-case
      *> id: 2002-SR-8_3_2-4-control
      *> rules: [2002-SR-8.3.2-4, 1985-SR-IV.4.2.1-4, 2002-SR-8.8.1.1-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_2-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAREN1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 999 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE X = (1 + 2).
           DISPLAY "OK".
           STOP RUN.
