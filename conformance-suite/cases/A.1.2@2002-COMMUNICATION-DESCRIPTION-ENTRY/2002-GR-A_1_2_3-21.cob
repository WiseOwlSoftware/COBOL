      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-21
      *> rules: [2002-GR-A.1.2.3-21]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR21 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does table A.1 assign status key
      *> value "30" to a SEND whose destination count is 0? Is that
      *> status set (rather than another, or an MCS-dependent result)
      *> when no message control system is configured? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG                PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO OUT-COUNT
           MOVE 5 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           SEND OUT-CD FROM MSG WITH EMI
           DISPLAY OUT-STATUS
           STOP RUN.
