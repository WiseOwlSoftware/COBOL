      *>--- conformance-case
      *> id: fn85-random-is-spread-over-the-interval
      *> rules: [1989-GR-A.2.35.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.35.1: RANDOM returns "a numeric value that is a
      *> pseudo-random number from a rectangular distribution", between
      *> zero and one (§1989:A.2.35.4 RV2). Of 2000 numbers of such a
      *> distribution about 500 lie in each quarter of the interval; a
      *> quarter with less than 400 is more than five standard
      *> deviations away. Nearly every number has a fraction, which an
      *> integer function could not return. Fails if the numbers are
      *> not spread evenly, or if the function returns one value again
      *> and again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AF04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-VALUE    PIC 9V9(6).
       01  WS-PLACE    PIC 9.
       01  WS-I        PIC 9(4).
       01  WS-FRACTION PIC 9(4) VALUE ZERO.
       01  WS-COUNTS.
           02  WS-COUNT PIC 9(4) OCCURS 4 VALUE ZERO.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE WS-VALUE = FUNCTION RANDOM (1)
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2000
               COMPUTE WS-VALUE = FUNCTION RANDOM
               IF WS-VALUE > 0 AND WS-VALUE < 1
                   ADD 1 TO WS-FRACTION
               END-IF
               COMPUTE WS-PLACE = WS-VALUE * 4 + 1
               ADD 1 TO WS-COUNT (WS-PLACE)
           END-PERFORM
           PERFORM VARYING WS-PLACE FROM 1 BY 1
               UNTIL WS-PLACE > 4
               IF WS-COUNT (WS-PLACE) > 400
                   DISPLAY "QUARTER FILLED"
               ELSE
                   DISPLAY "QUARTER NOT FILLED"
               END-IF
           END-PERFORM
           IF WS-FRACTION > 1950
               DISPLAY "FRACTIONS"
           ELSE
               DISPLAY "NO FRACTIONS"
           END-IF
           STOP RUN.
