      *>--- conformance-case
      *> id: pb7711_standard_float_underflow
      *> rules: [GR-14.7.5-4, GR-14.7.5-L3.5, GR-14.7.4.3-3,
      *>     GR-14.7.4.3-4, 2014-GR-14.7.4-4, 2014-GR-14.7.4-L3.5,
      *>    2014-GR-14.7.3.2-3, 2014-GR-14.7.3.2-4]
      *> accept: {from: 2014}
      *> requires: [A.3-14, A.3-17, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> An underflow into a STANDARD floating-point usage and into a
      *> floating-point numeric-edited item, under native arithmetic.
      *> With ON SIZE ERROR both editions name it (§2014:14.7.4 GR4,
      *> §2023:14.7.5 GR4): the resultant is unchanged. Without the
      *> phrase, checking on, §2014:14.7.4 rule 5 sets
      *> EC-SIZE-TRUNCATION; §2023:14.7.5 rule 5 does so only while
      *> rounding is PROHIBITED, so B takes zero at 2023 and PROHIBITED
      *> raises at both.
      *> The test follows the rounding ("after ... any applicable
      *> rounding specifications"): 6.0E-10 into PIC +9.99E+9 is nearer
      *> to 1.00E-9 than to zero, the two values around it, so ROUNDED
      *> (NEAREST-AWAY-FROM-ZERO) stores 1.00E-9; 4.0E-10 is nearer to
      *> zero, the size error; MODE AWAY-FROM-ZERO takes 4.0E-10 to
      *> 1.00E-9 and -4.0E-10 to -1.00E-9.
      *> A subnormal is a value the format holds: 1.0E-40 is stored.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7711SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B USAGE FLOAT-BINARY-32.
       01  E PIC +9.99E+9.
       01  RAISED PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-P.
           MOVE FUNCTION EXCEPTION-STATUS TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1 TO B
           COMPUTE B = 1.0E-60
               ON SIZE ERROR
                   IF B = 1 DISPLAY "B1 SIZE ERROR, B KEPT" END-IF
               NOT ON SIZE ERROR DISPLAY "B1 STORED"
           END-COMPUTE
           COMPUTE B = 1.0E-40
               ON SIZE ERROR DISPLAY "B2 SIZE ERROR"
               NOT ON SIZE ERROR
                   IF B > 0 DISPLAY "B2 STORED" END-IF
           END-COMPUTE
           MOVE "NONE" TO RAISED
           COMPUTE B = 1.0E-60.
           DISPLAY "B3 " RAISED
           MOVE "NONE" TO RAISED
           COMPUTE B ROUNDED MODE IS PROHIBITED = 1.0E-60.
           DISPLAY "B4 " RAISED
           MOVE 1 TO E
           COMPUTE E ROUNDED = 6.0E-10
               ON SIZE ERROR DISPLAY "E1 SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "E1 STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED = 4.0E-10
               ON SIZE ERROR DISPLAY "E2 SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "E2 STORED " E
           END-COMPUTE
           COMPUTE E ROUNDED MODE IS AWAY-FROM-ZERO = 4.0E-10
               ON SIZE ERROR DISPLAY "E3 SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "E3 STORED " E
           END-COMPUTE
           COMPUTE E ROUNDED MODE IS AWAY-FROM-ZERO = -4.0E-10
               ON SIZE ERROR DISPLAY "E4 SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "E4 STORED " E
           END-COMPUTE
           STOP RUN.
