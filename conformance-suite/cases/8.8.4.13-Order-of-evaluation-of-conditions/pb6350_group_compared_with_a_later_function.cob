      *>--- conformance-case
      *> id: pb6350_group_compared_with_a_later_function
      *> rules: [GR-8.8.4.13-2, 2014-GR-8.8.4.3-2, 2002-GR-8.8.4.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.13 GR2: functions are evaluated "if and when the
      *> conditions containing them are evaluated". Each group holds
      *> the characters A1B2, which the function returns, and a group
      *> is compared as an alphanumeric item (§2023:8.8.4.2.4), so each
      *> relation is true wherever its condition is written: as the
      *> second operand of OR, in a WHEN phrase, at an end of a range,
      *> in PERFORM UNTIL and SEARCH WHEN.
      *> The item of each group is numeric, so a group moved for the
      *> comparison without its characters prints NO in its leg only.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB6350UF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "A1B2" TO R
           GOBACK.
       END FUNCTION PB6350UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6350D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       REPOSITORY.
           FUNCTION PB6350UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONE PIC 9 VALUE 1.
       01 G0 VALUE "A1B2".
          05 L0 PIC 9(4).
       01 G1 VALUE "A1B2".
          05 L1 PIC 9(4).
       01 G2 VALUE "A1B2".
          05 L2 PIC 9(4).
       01 G3 VALUE "A1B2".
          05 L3 PIC 9(4).
       01 G4 VALUE "A1B2".
          05 L4 PIC 9(4).
       01 G5 VALUE "A1B2".
          05 L5 PIC 9(4).
       01 I PIC 99.
       01 TBL.
          05 TE PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           IF G0 = FUNCTION PB6350UF DISPLAY "FIRST YES"
             ELSE DISPLAY "FIRST NO" END-IF
           IF ONE = 2 OR G1 = FUNCTION PB6350UF DISPLAY "SECOND YES"
             ELSE DISPLAY "SECOND NO" END-IF
           EVALUATE G2
             WHEN FUNCTION PB6350UF THRU "A1B3" IN AL
               DISPLAY "RANGE YES"
             WHEN OTHER DISPLAY "RANGE NO"
           END-EVALUATE
           EVALUATE TRUE
             WHEN G3 = FUNCTION PB6350UF DISPLAY "WHEN YES"
             WHEN OTHER DISPLAY "WHEN NO"
           END-EVALUATE
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I > 3 OR G4 = FUNCTION PB6350UF
             CONTINUE
           END-PERFORM
           IF I = 1 DISPLAY "UNTIL YES" ELSE DISPLAY "UNTIL NO" END-IF
           SET IX TO 1
           SEARCH TE AT END DISPLAY "SEARCH NO"
             WHEN G5 = FUNCTION PB6350UF DISPLAY "SEARCH YES"
           END-SEARCH
           STOP RUN.
       END PROGRAM PB6350D.
