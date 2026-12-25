      *>--- conformance-case
      *> id: pb8090_function_operand_sum_keeps_every_digit
      *> rules: [GR-14.9.2.4-4, GR-14.9.44.4-4, 2002-GR-14.8.2.3-4,
      *>    2002-GR-14.8.40.3-4, 2014-GR-14.9.2.3-4,
      *>    2014-GR-14.9.40.3-4, 2002-SR-14.6.6-2]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> 14.9.2.4 GR4 and 14.9.44.4 GR4 (2002: 14.8.2.3 and 14.8.40.3
      *> GR4; 2014: 14.9.2.3 and 14.9.40.3 GR4): under native
      *> arithmetic "enough places shall be carried so as not to lose
      *> any significant digits during execution" (SUBTRACT omits
      *> "any") unless an operand is "described with usage"
      *> binary-char ... float-extended. A function has no usage
      *> (14.7.7 SR2 lists "an intrinsic function" beside those
      *> usages), so its value is added and subtracted with every
      *> digit.
      *> LESS   10**30 + 1 - 0.00001 is below 10**30 + 1: truncated,
      *>        it is 10**30. The difference has 36 digits, and one
      *>        rounded to 34 is 10**30 + 1.
      *> GIV    the same difference GIVING.
      *> NEAR   the same difference ROUNDED is 10**30 + 1.
      *> MORE   10**30 + 1 + 0.99999 truncated is 10**30 + 1; one
      *>        rounded to 34 digits is 10**30 + 2.
      *> MAX    the value of MAX is the content of its FLOAT-LONG
      *>        argument, 10. The operand of the ADD is the function
      *>        and no FLOAT-LONG item: 10**30 + 1 + 10.
      *> ROOT   SQRT (16) is 4: 10**30 + 1 + 4, ROUNDED because native
      *>        arithmetic may return an approximation of the root.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8090C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L USAGE FLOAT-LONG VALUE 10.
       01 X PIC 9(31).
       01 Y PIC 9(31) VALUE 1000000000000000000000000000001.
       01 E PIC Z(30)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE Y TO X
           SUBTRACT FUNCTION NUMVAL ("0.00001") FROM X
           MOVE X TO E DISPLAY "LESS  " E
           SUBTRACT FUNCTION NUMVAL ("0.00001") FROM Y GIVING X
           MOVE X TO E DISPLAY "GIV   " E
           SUBTRACT FUNCTION NUMVAL ("0.00001") FROM Y
               GIVING X ROUNDED
           MOVE X TO E DISPLAY "NEAR  " E
           ADD FUNCTION NUMVAL ("0.99999") Y GIVING X
           MOVE X TO E DISPLAY "MORE  " E
           ADD FUNCTION MAX (L 5) Y GIVING X
           MOVE X TO E DISPLAY "MAX   " E
           ADD FUNCTION SQRT (16) Y GIVING X ROUNDED
           MOVE X TO E DISPLAY "ROOT  " E
           STOP RUN.
