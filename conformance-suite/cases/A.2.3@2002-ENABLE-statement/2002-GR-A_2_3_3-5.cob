      *>--- conformance-case
      *> id: 2002-GR-A_2_3_3-5
      *> rules: [2002-GR-A.2.3.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.3.3 GR5 (ENABLE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With destinations and the KEY password
      *> implementor-defined, and the communication facility optional,
      *> what portable result, such as a STATUS KEY value, shows paths
      *> enabled only up to occurrence data-name-1? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLOUT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           DESTINATION TABLE OCCURS 3 TIMES INDEXED BY OUT-IX
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO OUT-COUNT
           MOVE "TERM1" TO OUT-DEST (1)
           MOVE "TERM2" TO OUT-DEST (2)
           MOVE "TERM3" TO OUT-DEST (3)
           ENABLE OUTPUT OUT-CD WITH KEY "SECRET"
           DISPLAY OUT-COUNT
           DISPLAY OUT-DEST (1) (1:5)
           DISPLAY OUT-DEST (2) (1:5)
           STOP RUN.
