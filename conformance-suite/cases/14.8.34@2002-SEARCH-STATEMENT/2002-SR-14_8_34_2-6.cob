      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-6
      *> rules: [2002-SR-14.8.34.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR6 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA.
          05 FILLER PIC X(4) VALUE "01AA".
          05 FILLER PIC X(4) VALUE "03BB".
          05 FILLER PIC X(4) VALUE "05CC".
          05 FILLER PIC X(4) VALUE "07DD".
       01 TBL REDEFINES TBL-DATA.
          05 ENT OCCURS 4 TIMES
                 ASCENDING KEY IS ENT-KEY
                 INDEXED BY IX IX2.
             10 ENT-KEY PIC 99.
             10 ENT-VAL PIC XX.
       01 W-KEY PIC 99.
       01 W-POS PIC 9.
       01  W-POS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO W-KEY
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = W-KEY
                   SET W-POS TO IX
                   MOVE W-POS TO W-POS-E
                   DISPLAY ENT-VAL (IX) " " W-POS-E
           END-SEARCH
           MOVE 4 TO W-KEY
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = W-KEY
                   DISPLAY ENT-VAL (IX)
           END-SEARCH
           STOP RUN.
