      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-2-control
      *> rules: [2002-SR-8.3.1.2.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_2_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE X = 1.234567890123456789012345678901E2
           DISPLAY "OK"
           STOP RUN.
