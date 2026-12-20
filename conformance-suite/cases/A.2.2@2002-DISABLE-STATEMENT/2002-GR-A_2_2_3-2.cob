      *>--- conformance-case
      *> id: 2002-GR-A_2_2_3-2
      *> rules: [2002-GR-A.2.2.3-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.3 GR2 (DISABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What observable program outcome, if any, does the 2002
      *> text tie to when the MCS performs the logical disconnection
      *> after DISABLE, or to not cutting off a message in transmission?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISABLE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG    PIC X VALUE 'N'.
       COMMUNICATION SECTION.
       CD  COMM-OUT FOR OUTPUT
           DESTINATION COUNT IS CO-DC
           TEXT LENGTH IS CO-TL
           STATUS KEY IS CO-SK
           ERROR KEY IS CO-EK
           SYMBOLIC DESTINATION IS CO-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'START'
           IF WS-FLAG = 'Y'
               MOVE 1 TO CO-DC
               MOVE 'TERM1' TO CO-SD
               DISABLE OUTPUT COMM-OUT
               DISPLAY 'DISABLED'
           END-IF
           DISPLAY 'END'
           STOP RUN.
