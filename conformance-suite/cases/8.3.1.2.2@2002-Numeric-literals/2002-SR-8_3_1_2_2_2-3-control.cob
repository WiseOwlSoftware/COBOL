      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-3-control
      *> rules: [2002-SR-8.3.1.2.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_2_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE X = 1.5E002
           DISPLAY "OK"
           STOP RUN.
