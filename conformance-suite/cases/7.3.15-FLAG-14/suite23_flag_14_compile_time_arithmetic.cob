      *>--- conformance-case
      *> id: suite23_flag_14_compile_time_arithmetic
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: 7.3.6.3 GR2 leaves the arithmetic open.
      *> §2023:7.3.15.4 GR4 b): "COMPILE-TIME-ARITHMETIC-EXPRESSIONS. A
      *> compile-time arithmetic expression that could give a different
      *> result shall be flagged."
      *> The mode of arithmetic is the implementor's in 2023 and was
      *> prescribed before (§2023:E.2 item 6). The quotient 100 / 7 has
      *> no exact decimal value, so the product after it could differ;
      *> the program does not show it.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 COMPILE-TIME-ARITHMETIC-EXPRESSIONS ON
       01 C-N CONSTANT AS 100 / 7 * 7.
       01 W-N PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE C-N TO W-N
           IF W-N = 99 OR W-N = 100
               DISPLAY "99 OR 100"
           END-IF
           STOP RUN.
