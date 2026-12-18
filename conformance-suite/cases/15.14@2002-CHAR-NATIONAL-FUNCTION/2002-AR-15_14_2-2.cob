      *>--- conformance-case
      *> id: 2002-AR-15_14_2-2
      *> rules: [2002-AR-15.14.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.2 AR2 (CHAR-NATIONAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N.
       01 N2 PIC N.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR-NATIONAL(1) TO N1
           MOVE FUNCTION CHAR-NATIONAL(2) TO N2
           IF FUNCTION LENGTH(FUNCTION CHAR-NATIONAL(2)) = 1
               DISPLAY "LEN OK"
           ELSE
               DISPLAY "LEN BAD"
           END-IF
           IF N1 < N2
               DISPLAY "ORDER OK"
           ELSE
               DISPLAY "ORDER BAD"
           END-IF
           STOP RUN.
