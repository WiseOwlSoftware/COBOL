      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-5
      *> rules: [2002-GR-A.2.5.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR5 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 standard require a queue name the
      *> program never defined to the MCS (e.g. NOSUCHQUEUE) to be
      *> unknown, so RECEIVE runs WITH DATA rather than NO DATA or
      *> suspending? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-AREA         PIC X(80).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-REC.
           05  CD-QUEUE     PIC X(12).
           05  CD-SQ1       PIC X(12).
           05  CD-SQ2       PIC X(12).
           05  CD-SQ3       PIC X(12).
           05  CD-DATE      PIC 9(6).
           05  CD-TIME      PIC 9(8).
           05  CD-SOURCE    PIC X(12).
           05  CD-LEN       PIC 9(4).
           05  CD-END-KEY   PIC X.
           05  CD-STATUS    PIC XX.
           05  CD-COUNT     PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NOSUCHQUEUE" TO CD-QUEUE
           MOVE SPACES TO CD-SQ1 CD-SQ2 CD-SQ3
           RECEIVE CD-IN MESSAGE INTO MSG-AREA
               NO DATA
                   DISPLAY "NO DATA BRANCH"
               WITH DATA
                   DISPLAY "WITH DATA BRANCH"
           END-RECEIVE
           DISPLAY "END OF RECEIVE"
           STOP RUN.
