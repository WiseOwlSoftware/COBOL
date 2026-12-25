      *>--- conformance-case
      *> id: pb7712_rounded_past_the_sdidi
      *> rules: [GR-14.7.4.3-4, GR-14.7.4.3-10, 2014-GR-14.7.3.2-11,
      *>    2014-DOC-A.3-1, 2014-GR-14.7.3.2-4, 2014-GR-14.7.3.2-10,
      *>    DOC-A.3-1]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-14, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> A value ROUNDED past the largest standard-decimal intermediate
      *> data item, 9.999999999999999999999999999999999E+6144 (34
      *> nines), into an item whose exponent has four digits.
      *> §2014:14.7.3.2 GR11 a): "If the rounding specification would
      *> result in a value that is farther from zero than is allowed for
      *> an SBIDI or SDIDI respectively, the EC-SIZE-OVERFLOW exception
      *> condition is set to exist, the size error condition exists, and
      *> the content of the resultant identifier is unchanged."
      *> §2023:14.7.4.3 has no such rule: the nearest value of three
      *> digits is 1.00E+6145, which the item holds.
      *> R: ROUNDED. T: MODE IS TRUNCATION stays within the range.
      *> N: the negative value. C: one power of ten lower, 1.00E+6144,
      *> is within the range at both editions.
      *> D: no phrase, checking on: the name of the condition.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7712RS.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9.99E+9999.
       01  RAISED PIC X(20) VALUE "NONE".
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
           MOVE 1 TO E
           COMPUTE E ROUNDED =
               9.999999999999999999999999999999999E+6144
               ON SIZE ERROR DISPLAY "R SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "R STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS TRUNCATION =
               9.999999999999999999999999999999999E+6144
               ON SIZE ERROR DISPLAY "T SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "T STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED =
               -9.999999999999999999999999999999999E+6144
               ON SIZE ERROR DISPLAY "N SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "N STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED =
               9.999999999999999999999999999999999E+6143
               ON SIZE ERROR DISPLAY "C SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "C STORED " E
           END-COMPUTE
           COMPUTE E ROUNDED =
               9.999999999999999999999999999999999E+6144.
           DISPLAY "D " RAISED
           STOP RUN.
