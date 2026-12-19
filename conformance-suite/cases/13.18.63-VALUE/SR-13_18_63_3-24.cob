      *>--- conformance-case
      *> id: SR-13_18_63_3-24
      *> rules: [SR-13.18.63.3-24]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR24 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the UNDECIDED
      *> drafts (checked against the 2023 text, §2023:13.18.63.3 SR17)
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: SR24 makes SR10 and SR17 apply to Format 3
      *> (condition-name); the draft never used VALUES, so it showed
      *> neither. Write one 88 with VALUES. (§2023:13.18.63.3 SR17)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC S9(3) VALUE -12.
       01 WS-ALPHA PIC X(5) VALUE "AB".
       01 WS-CODE PIC 9 VALUE 5.
          88 MID-RANGE VALUE 3 THRU 6.
          88 LOW-RANGE VALUES 0 THRU 2.
       PROCEDURE DIVISION.
           IF WS-NUM = -12
              DISPLAY "NUM OK"
           ELSE
              DISPLAY "NUM BAD"
           END-IF
           DISPLAY "[" WS-ALPHA "]"
           IF MID-RANGE
              DISPLAY "MID TRUE"
           ELSE
              DISPLAY "MID FALSE"
           END-IF
           IF LOW-RANGE
              DISPLAY "LOW TRUE"
           ELSE
              DISPLAY "LOW FALSE"
           END-IF
           STOP RUN.
