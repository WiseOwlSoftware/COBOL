      *>--- conformance-case
      *> id: w85_pb7024_fn_table
      *> rules: [1989-GR-A.2.4-p1, 1989-GR-A.2.4-p2, 1989-GR-A.2.4-p3,
      *>    1989-AR-A.2.19.3-1, 1989-GR-A.2.26.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.4 p1 "Table 1 on pages A-30 through A-32 summarizes
      *> the functions that are available"; p2 "The Arguments column
      *> defines the type and number of arguments"; p3 "A means
      *> alphabetic I means integer N means numeric X means
      *> alphanumeric". Every function of Table 1 is called with
      *> arguments of the types its Arguments column gives. kb/Work
      *> PB7024: the portable form of 1989-GR-A_2_4-p1. CHAR, ORD and
      *> MIN of alphanumeric arguments read the program collating
      *> sequence, so the program names STANDARD-1 as its sequence
      *> (§1985:VI.4.5.4 GR4a: the sequence "defined in American
      *> National Standard X3.4-1977"; "The lowest ordinal position
      *> is 1", §1989:A.2.31.1 p1): A is code 65, so ORD ("A") = 66.
      *> A result the text calls an approximation (the transcendental
      *> functions, ANNUITY, PRESENT-VALUE, STANDARD-DEVIATION and
      *> VARIANCE) is checked within 0.0001 of its value, since the
      *> text fixes no accuracy; lowercase letters
      *> appear only through LOWER-CASE, since a character set need
      *> not hold them (§1985:III.2 p331). Each check that holds
      *> adds 1 to WS-OK; FN-TABLE OK when all 42 hold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85FNTAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OK   PIC 99 VALUE 0.
       01  WS-A    PIC A(3) VALUE "ABC".
       01  WS-X    PIC X(3) VALUE "ABC".
       01  WS-I    PIC 9(4) VALUE 3.
       01  WS-N    PIC 9V9  VALUE 0.5.
       01  WS-R    PIC S9(8)V9(6).
       01  WS-S    PIC X(21).
       01  WS-OK-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE WS-R = FUNCTION ACOS (1).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ANNUITY (0, 4).
           IF WS-R > 0.2499 AND WS-R < 0.2501 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ASIN (0).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ATAN (0).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           IF FUNCTION CHAR (66) = "A" ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION COS (0).
           IF WS-R > 0.9999 AND WS-R < 1.0001 ADD 1 TO WS-OK.
           MOVE FUNCTION CURRENT-DATE TO WS-S.
           IF WS-S (1:8) IS NUMERIC ADD 1 TO WS-OK.
           IF FUNCTION DATE-OF-INTEGER (1) = 16010101
               ADD 1 TO WS-OK.
           IF FUNCTION DAY-OF-INTEGER (1) = 1601001 ADD 1 TO WS-OK.
           IF FUNCTION FACTORIAL (WS-I) = 6 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER (-1.5) = -2 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-OF-DATE (16010102) = 2
               ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-OF-DAY (1601002) = 2 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-PART (-1.5) = -1 ADD 1 TO WS-OK.
           IF FUNCTION LENGTH (WS-A) = 3 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION LOG (1).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION LOG10 (100).
           IF WS-R > 1.9999 AND WS-R < 2.0001 ADD 1 TO WS-OK.
           IF FUNCTION UPPER-CASE (FUNCTION LOWER-CASE (WS-A))
               = "ABC" ADD 1 TO WS-OK.
           IF FUNCTION MAX (1, WS-I, 2) = 3 ADD 1 TO WS-OK.
           IF FUNCTION MEAN (1, 2, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION MEDIAN (1, 9, 3) = 3 ADD 1 TO WS-OK.
           IF FUNCTION MIDRANGE (1, 9, 3) = 5 ADD 1 TO WS-OK.
           IF FUNCTION MIN (WS-A, "ABD") = "ABC" ADD 1 TO WS-OK.
           IF FUNCTION MOD (-7, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION NUMVAL (" 12.5 ") = 12.5 ADD 1 TO WS-OK.
           IF FUNCTION NUMVAL-C ("$1,234", "$") = 1234
               ADD 1 TO WS-OK.
           IF FUNCTION ORD ("A") = 66 ADD 1 TO WS-OK.
           IF FUNCTION ORD-MAX (1, 9, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION ORD-MIN (4, 9, 3) = 3 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION PRESENT-VALUE (0, 1, 2).
           IF WS-R > 2.9999 AND WS-R < 3.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION RANDOM (1).
           IF WS-R >= 0 AND WS-R < 1 ADD 1 TO WS-OK.
           IF FUNCTION RANGE (1, 9, 3) = 8 ADD 1 TO WS-OK.
           IF FUNCTION REM (-7, 3) = -1 ADD 1 TO WS-OK.
           IF FUNCTION REVERSE (WS-X) = "CBA" ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION SIN (0).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION SQRT (4).
           IF WS-R > 1.9999 AND WS-R < 2.0001 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION STANDARD-DEVIATION (2, 2).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           IF FUNCTION SUM (1, WS-N, 2) = 3.5 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION TAN (0).
           IF WS-R > -0.0001 AND WS-R < 0.0001 ADD 1 TO WS-OK.
           IF FUNCTION UPPER-CASE (WS-A) = "ABC" ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION VARIANCE (1, 3).
           IF WS-R > 0.9999 AND WS-R < 1.0001 ADD 1 TO WS-OK.
           MOVE FUNCTION WHEN-COMPILED TO WS-S.
           IF WS-S (1:8) IS NUMERIC ADD 1 TO WS-OK.
           IF WS-OK = 42
               DISPLAY "FN-TABLE OK"
           ELSE
               MOVE WS-OK TO WS-OK-E
               DISPLAY "FN-TABLE FAIL " WS-OK-E
           END-IF.
           STOP RUN.
