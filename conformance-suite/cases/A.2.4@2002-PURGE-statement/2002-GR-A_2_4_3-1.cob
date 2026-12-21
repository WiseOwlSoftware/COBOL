      *>--- conformance-case
      *> id: 2002-GR-A_2_4_3-1
      *> rules: [2002-GR-A.2.4.3-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.3 GR1 (PURGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Without a defined MCS and destination, what
      *> program-visible result, if any (e.g. STATUS KEY value), does
      *> the 2002 text require after PURGE removes a partial message?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PURGETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DO-PURGE PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-DO-PURGE = "Y"
               PURGE OUT-CD
               DISPLAY "PURGE EXECUTED"
           ELSE
               DISPLAY "PURGE NOT EXECUTED"
           END-IF
           DISPLAY "PURGE ACCEPTED"
           STOP RUN.
