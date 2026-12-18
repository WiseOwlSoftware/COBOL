      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-17
      *> rules: [2002-GR-A.2.6.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR17 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which devices lack support for character replacement
      *> is implementor-defined and external to the run unit. By what
      *> observable program outcome, if any, can superimposition be
      *> witnessed? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDREPL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG-TEXT     PIC X(10) VALUE "HELLO-LINE".
       01  DO-SEND      PIC X     VALUE "N".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT
           MOVE 10 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           IF DO-SEND = "Y"
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING 1 LINE REPLACING LINE
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING 0 LINES
           END-IF
           DISPLAY "LEN=" OUT-LEN
           DISPLAY "TEXT=" MSG-TEXT(1:OUT-LEN)
           STOP RUN.
