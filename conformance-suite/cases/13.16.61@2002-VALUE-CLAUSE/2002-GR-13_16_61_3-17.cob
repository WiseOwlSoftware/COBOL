      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-17
      *> rules: [2002-GR-13.16.61.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR17 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "Y".
          88 IS-YES VALUE "Y" WHEN SET TO FALSE "N".
       PROCEDURE DIVISION.
           SET IS-YES TO FALSE
           DISPLAY WS-FLAG
           MOVE "X" TO WS-FLAG
           IF IS-YES
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
