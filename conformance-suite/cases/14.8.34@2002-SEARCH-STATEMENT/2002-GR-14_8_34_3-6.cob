      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-6
      *> rules: [2002-GR-14.8.34.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.3 GR6 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-VALS PIC X(9) VALUE "300100200".
       01 TBL-AREA REDEFINES TBL-VALS.
           05 ENT OCCURS 3 TIMES
                  ASCENDING KEY IS K
                  INDEXED BY IX.
               10 K PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN K (IX) = 150
                   DISPLAY "FOUND"
           END-SEARCH
           DISPLAY "DONE"
           STOP RUN.
