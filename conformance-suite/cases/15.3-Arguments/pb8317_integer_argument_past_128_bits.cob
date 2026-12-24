      *>--- conformance-case
      *> id: pb8317_integer_argument_past_128_bits
      *> rules: [AR-15.3-6, AR-15.64.3-1, RV-15.64.4-1, RV-15.9.4-1, RV-15.13.4-1, RV-15.75.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-22, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the value a FLOAT-LONG item holds for 1.0E+39 is the
      *> implementor's (binary64 here), and so is the device form of a
      *> boolean item in DISPLAY (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8317: an integer argument that is the INTEGER of a
      *> finite floating-point value of more than 128 bits.
      *>
      *> ISO 15.64.3 AR1: "Argument-1 and argument-2 shall be integers."
      *> FUNCTION INTEGER of a finite value is one, however large, so no
      *> argument rule is broken: each function has its value, and under
      *> checking no condition is raised (RAISED stays 00). A carrier of
      *> 128 bits that refuses the value gives 0 and raises.
      *>
      *> C, the binary64 nearest to 10 ** 39, is
      *> 999999999999999939709166371603178586112; D that of 10 ** 300.
      *>  1 C modulo 7 is 5;  2 so with INTEGER-PART;  3 REM agrees;
      *>  4 D modulo 7 is 1;  5 - C: 7 - 5 = 2, MOD being floored;
      *>  6 7 modulo C is 7;  7 C modulo D is C, and C / C is 1;
      *>  8 1.0E+37, which 128 bits hold, modulo 7 is 4;
      *>  9 the comparison and 10 the receiver of a MOVE see the same 5.
      *> 11 ANNUITY (0.5 n) is 0.5 / (1 - 1.5 ** - n), 0.5 for this n;
      *> 12 ANNUITY (0 n) is 1 / n, and times n it is 1.
      *> 13 the binary representation of C in 140 positions.
      *> 14 RANDOM of a positive integer is from 0 to less than 1, and
      *>    the same seed gives the same number.
      *> 15, 16 what a rule does refuse still raises the condition: a zero
      *>    argument-2 of MOD (15.64.3 AR2), a negative seed (15.75.3 AR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8317.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C FLOAT-LONG VALUE 1.0E+39.
       01 D FLOAT-LONG VALUE 1.0E+300.
       01 E FLOAT-LONG VALUE 1.0E+37.
       01 R PIC -9.
       01 Q PIC 9.9(9).
       01 Q2 PIC 9.9(9).
       01 B PIC 1(140).
       01 RAISED PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-P.
           ADD 1 TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "UNCHECKED".
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (C) 7).
           DISPLAY "1 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER-PART (C) 7).
           DISPLAY "2 " R " " RAISED.
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (C) 7).
           DISPLAY "3 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (D) 7).
           DISPLAY "4 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (- FUNCTION INTEGER (C) 7).
           DISPLAY "5 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (7 FUNCTION INTEGER (C)).
           DISPLAY "6 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (C)
               FUNCTION INTEGER (D)) / FUNCTION INTEGER (C).
           DISPLAY "7 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (E) 7).
           DISPLAY "8 " R " " RAISED.
           IF FUNCTION MOD (FUNCTION INTEGER (C) 7) = 5
               DISPLAY "9 EQUAL " RAISED.
           MOVE FUNCTION MOD (FUNCTION INTEGER (C) 7) TO R.
           DISPLAY "10 " R " " RAISED.
           COMPUTE Q = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (C)).
           DISPLAY "11 " Q " " RAISED.
           COMPUTE Q ROUNDED = FUNCTION ANNUITY
               (0 FUNCTION INTEGER (C)) * C.
           DISPLAY "12 " Q " " RAISED.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (FUNCTION INTEGER (C) 140)
               TO B.
           DISPLAY "13 " B (1:70).
           DISPLAY "   " B (71:70) " " RAISED.
           COMPUTE Q = FUNCTION RANDOM (FUNCTION INTEGER (C)).
           COMPUTE Q2 = FUNCTION RANDOM (FUNCTION INTEGER (C)).
           IF Q < 1 AND Q = Q2 DISPLAY "14 SAME " RAISED.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
           DISPLAY "CHECKED".
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (C) 7).
           DISPLAY "1 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER-PART (C) 7).
           DISPLAY "2 " R " " RAISED.
           COMPUTE R = FUNCTION REM (FUNCTION INTEGER (C) 7).
           DISPLAY "3 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (D) 7).
           DISPLAY "4 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (- FUNCTION INTEGER (C) 7).
           DISPLAY "5 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (7 FUNCTION INTEGER (C)).
           DISPLAY "6 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (C)
               FUNCTION INTEGER (D)) / FUNCTION INTEGER (C).
           DISPLAY "7 " R " " RAISED.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (E) 7).
           DISPLAY "8 " R " " RAISED.
           IF FUNCTION MOD (FUNCTION INTEGER (C) 7) = 5
               DISPLAY "9 EQUAL " RAISED.
           MOVE FUNCTION MOD (FUNCTION INTEGER (C) 7) TO R.
           DISPLAY "10 " R " " RAISED.
           COMPUTE Q = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (C)).
           DISPLAY "11 " Q " " RAISED.
           COMPUTE Q ROUNDED = FUNCTION ANNUITY
               (0 FUNCTION INTEGER (C)) * C.
           DISPLAY "12 " Q " " RAISED.
           MOVE FUNCTION BOOLEAN-OF-INTEGER (FUNCTION INTEGER (C) 140)
               TO B.
           DISPLAY "13 " B (1:70).
           DISPLAY "   " B (71:70) " " RAISED.
           COMPUTE Q = FUNCTION RANDOM (FUNCTION INTEGER (C)).
           COMPUTE Q2 = FUNCTION RANDOM (FUNCTION INTEGER (C)).
           IF Q < 1 AND Q = Q2 DISPLAY "14 SAME " RAISED.
           MOVE 9 TO R.
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (C) 0).
           DISPLAY "15 " R " " RAISED.
           MOVE 9 TO Q.
           COMPUTE Q = FUNCTION RANDOM (- FUNCTION INTEGER (C)).
           DISPLAY "16 " Q " " RAISED.
           STOP RUN.
