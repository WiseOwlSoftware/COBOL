      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-13
      *> rules: [2002-GR-A.2.6.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR13 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any program-observable effect
      *> (CD status key, DISPLAYed data) by which a program can tell
      *> whether the MCS ignored ADVANCING when identifier-2 is zero?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       01 END-IND PIC 9 VALUE 0.
       01 RUN-SEND PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
           IF RUN-SEND = 1
               MOVE 1 TO OUT-CNT
               MOVE 5 TO OUT-LEN
               MOVE "TERM1" TO OUT-DEST
               SEND OUT-CD FROM MSG WITH END-IND
                   AFTER ADVANCING 2 LINES
           END-IF
           DISPLAY END-IND
           DISPLAY MSG
           STOP RUN.
