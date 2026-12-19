      *>--- conformance-case
      *> id: SR-13_18_38_3-8
      *> rules: [SR-13.18.38.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR8 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA.
          05 FILLER PIC X(4) VALUE "10AA".
          05 FILLER PIC X(4) VALUE "20BB".
          05 FILLER PIC X(4) VALUE "30CC".
       01 TBL REDEFINES TBL-DATA.
          05 ENT OCCURS 3 TIMES
                 ASCENDING KEY IS ENT-K
                 INDEXED BY IX.
             10 ENT-K PIC 99.
             10 ENT-V PIC XX.
       PROCEDURE DIVISION.
           SEARCH ALL ENT
             AT END DISPLAY "NOT FOUND"
             WHEN ENT-K (IX) = 20
               DISPLAY ENT-V (IX)
           END-SEARCH
           SEARCH ALL ENT
             AT END DISPLAY "NOT FOUND"
             WHEN ENT-K (IX) = 25
               DISPLAY ENT-V (IX)
           END-SEARCH
           STOP RUN.
