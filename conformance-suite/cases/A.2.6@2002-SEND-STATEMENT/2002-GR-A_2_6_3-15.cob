      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-15
      *> rules: [2002-GR-A.2.6.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR15 (SEND statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which program-observable outcome, if any, does the
      *> 2002 text tie to the vertical repositioning a SEND ...
      *> ADVANCING performs on a communication device, given that the
      *> device is outside the program? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDADV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ADV-LINES      PIC S9(4) VALUE ZERO.
       01 RUN-SEND       PIC X VALUE "N".
       01 MSG            PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO ADV-LINES
           MOVE 5 TO OUT-LEN
           MOVE "TERM1" TO OUT-DEST
           IF RUN-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
                   AFTER ADVANCING ADV-LINES LINES
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING 1 LINE
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING PAGE
           END-IF
           IF ADV-LINES NOT NEGATIVE
               DISPLAY "ADV " ADV-LINES
           END-IF
           DISPLAY "DONE"
           STOP RUN.
