      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-25
      *> rules: [2002-GR-A.1.2.3-25]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR25 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Does the 2002 text define any way,
      *> short of an implementor-defined MCS, for a standalone program
      *> run to be 'scheduled by the MCS' with a message, so that the
      *> first RECEIVE on an INITIAL I-O CD can be observed? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * GR25: FIRST RECEIVE ON INITIAL I-O CD RETURNS THE MESSAGE
      * THAT CAUSED SCHEDULING; NOT MCS-SCHEDULED HERE, SO NOT RUN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR25CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG       PIC X(80) VALUE SPACES.
       01 WS-RUN-RECV  PIC X     VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IO FOR INITIAL I-O.
       01 CD-IO-REC.
          05 CD-MSG-DATE    PIC 9(6).
          05 CD-MSG-TIME    PIC 9(8).
          05 CD-SYM-TERM    PIC X(12).
          05 CD-TEXT-LEN    PIC 9(4).
          05 CD-END-KEY     PIC X.
          05 CD-STATUS-KEY  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-RUN-RECV = "Y"
               RECEIVE CD-IO MESSAGE INTO WS-MSG
                   NO DATA
                       DISPLAY "NO DATA"
               END-RECEIVE
               DISPLAY WS-MSG
           END-IF
           DISPLAY "INITIAL I-O CD ACCEPTED"
           STOP RUN.
