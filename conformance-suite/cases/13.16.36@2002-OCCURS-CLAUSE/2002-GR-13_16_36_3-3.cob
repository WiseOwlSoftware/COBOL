      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-3
      *> rules: [2002-GR-13.16.36.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR3 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYSRCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-VALUES.
          05 FILLER PIC X(4) VALUE "AA30".
          05 FILLER PIC X(4) VALUE "BB10".
          05 FILLER PIC X(4) VALUE "CC20".
       01 TBL REDEFINES TBL-VALUES.
          05 ENT OCCURS 3 TIMES
                 ASCENDING KEY IS ENT-KEY
                 INDEXED BY IX.
             10 ENT-DATA PIC XX.
             10 ENT-KEY  PIC 99.
       PROCEDURE DIVISION.
           SORT ENT
           DISPLAY TBL-VALUES
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 30
                   DISPLAY ENT-DATA (IX)
           END-SEARCH
           STOP RUN.
