      *>--- conformance-case
      *> id: GR-8_8_4_2_4-p2
      *> rules: [GR-8.8.4.2.4-p2]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.4: "When native arithmetic is in effect,
      *> comparison proceeds by the rules of native arithmetic." The
      *> value 0.5 is exact in every floating-point format, so a
      *> comparison "with respect to the algebraic value" finds the
      *> two equal by any such rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATREL.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 0.5.
       01 D1 PIC 9V9 VALUE 0.5.
       PROCEDURE DIVISION.
           IF F1 = 0.5 DISPLAY "1 EQUAL" ELSE DISPLAY "1 UNEQUAL".
           IF F1 = D1 DISPLAY "2 EQUAL" ELSE DISPLAY "2 UNEQUAL".
           IF F1 > D1 DISPLAY "3 GREATER" ELSE DISPLAY "3 NOT GREATER".
           STOP RUN.
