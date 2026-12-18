      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-15
      *> rules: [2002-GR-A.1.2.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR15 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Without an MCS and a SEND, what
      *> observable program outcome could show that output CD fields are
      *> not sent to the terminal, given that MOVE/DISPLAY of them
      *> prints the same whatever GR15 says? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT15.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OC-COUNT
           TEXT LENGTH IS OC-LEN
           STATUS KEY IS OC-STATUS
           ERROR KEY IS OC-ERR
           SYMBOLIC DESTINATION IS OC-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OC-COUNT
           MOVE 5 TO OC-LEN
           MOVE "TERM1" TO OC-DEST
           DISPLAY OC-COUNT
           DISPLAY OC-LEN
           DISPLAY "[" OC-DEST "]"
           STOP RUN.
