      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-1
      *> rules: [2002-GR-14.8.34.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.3 GR1 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TROW OCCURS 2 TIMES.
             10 TCELL PIC X OCCURS 3 TIMES INDEXED BY CX.
       01 RSUB PIC 9 VALUE 2.
       01 CX-NUM PIC 9 VALUE 0.
       01  CX-NUM-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEF" TO TBL
           SET CX TO 1
           SEARCH TCELL
               AT END
                   DISPLAY "NOT FOUND"
               WHEN TCELL (RSUB, CX) = "E"
                   SET CX-NUM TO CX
                   MOVE CX-NUM TO CX-NUM-E
                   DISPLAY "FOUND " CX-NUM-E
           END-SEARCH
           SET CX TO 1
           SEARCH TCELL
               AT END
                   DISPLAY "END"
               WHEN TCELL (RSUB, CX) = "B"
                   DISPLAY "BAD"
           END-SEARCH
           DISPLAY "DONE"
           STOP RUN.
