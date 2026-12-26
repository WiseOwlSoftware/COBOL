      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-23
      *> rules: [SR-13.18.63.3-31, 2002-SR-13.16.61.2-23,
      *>    GR-8.8.4.5.3-1, 2014-GR-8.8.4.1.4.2-1, 2002-GR-8.8.4.1.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR23 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.3 SR31 keeps the rule for alphanumeric literals.
      *> Fails if the range is not that of ALPHA-REV, where B is between
      *> C and A.
      *> §2023:8.8.4.5.3 GR1 (the same in §2014:8.8.4.1.4.2 GR1): the
      *> condition asks if the value is "within the specified range or
      *> ranges, including the end values"; §2002:8.8.4.1.4.2 GR1 has
      *> the end values too. So C and A, the two ends, are in it.
      *> Fails if an alphanumeric range leaves out one of its ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CH PIC X VALUE "C".
          88 IN-REV-RANGE VALUE "C" THRU "A" IN ALPHA-REV.
       PROCEDURE DIVISION.
           IF IN-REV-RANGE
              DISPLAY "C YES"
           ELSE
              DISPLAY "C NO"
           END-IF
           MOVE "B" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "B YES"
           ELSE
              DISPLAY "B NO"
           END-IF
           MOVE "A" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "A YES"
           ELSE
              DISPLAY "A NO"
           END-IF
           MOVE "D" TO WS-CH
           IF IN-REV-RANGE
              DISPLAY "D YES"
           ELSE
              DISPLAY "D NO"
           END-IF
           STOP RUN.
