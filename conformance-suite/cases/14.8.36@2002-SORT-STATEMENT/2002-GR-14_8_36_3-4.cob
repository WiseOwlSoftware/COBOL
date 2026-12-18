      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-4
      *> rules: [2002-GR-14.8.36.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR4 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "3A1B3C2D".
          05 E OCCURS 4 TIMES.
             10 K PIC 9.
             10 D PIC X.
       PROCEDURE DIVISION.
           SORT E ON ASCENDING KEY K
           DISPLAY K (1) D (1)
           DISPLAY K (2) D (2)
           DISPLAY K (3)
           DISPLAY K (4)
           IF (D (3) = "A" AND D (4) = "C")
              OR (D (3) = "C" AND D (4) = "A")
              DISPLAY "PAIR OK"
           ELSE
              DISPLAY "PAIR BAD"
           END-IF
           STOP RUN.
