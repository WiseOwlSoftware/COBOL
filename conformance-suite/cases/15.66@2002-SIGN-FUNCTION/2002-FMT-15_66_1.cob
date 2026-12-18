      *>--- conformance-case
      *> id: 2002-FMT-15_66_1
      *> rules: [2002-FMT-15.66.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.66.1 (SIGN function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -7.
       01 E PIC -9.
       PROCEDURE DIVISION.
           MOVE FUNCTION SIGN ( A ) TO E
           DISPLAY E
           IF FUNCTION SIGN ( A ) = FUNCTION SIGN ( A )
               DISPLAY "FORMAT ACCEPTED"
           END-IF
           STOP RUN.
