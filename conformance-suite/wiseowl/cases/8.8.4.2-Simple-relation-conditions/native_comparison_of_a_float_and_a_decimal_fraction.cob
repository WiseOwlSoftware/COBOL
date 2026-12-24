      *>--- conformance-case
      *> id: native_comparison_of_a_float_and_a_decimal_fraction
      *> rules: [GR-8.8.4.2.4-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Whether FLOAT-LONG 0.1 equals the literal 0.1 is a rule of
      *> native arithmetic, WiseOwl COBOL's here.
      *> The portable twin is
      *> GR-8_8_4_2_4-p2.
      *> §2023:8.8.4.2.4. Numeric comparison under standard-decimal arithmetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATRELW.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 0.1.
       01 D1 PIC 9V9 VALUE 0.1.
       PROCEDURE DIVISION.
           IF F1 = 0.1 DISPLAY "1 EQUAL" ELSE DISPLAY "1 UNEQUAL".
           IF F1 = D1 DISPLAY "2 EQUAL" ELSE DISPLAY "2 UNEQUAL".
           IF F1 > D1 DISPLAY "3 GREATER" ELSE DISPLAY "3 NOT GREATER".
           STOP RUN.
