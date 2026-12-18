      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-5
      *> rules: [2002-GR-A.2.6.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR5 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDGR5.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SYM-DEST.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "HELLO".
       01 DO-SEND PIC X VALUE "N".
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DC
           MOVE 5 TO TL
           MOVE "TERM1" TO SYM-DEST
           INSPECT MSG TALLYING CNT FOR ALL "L"
           IF DO-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
           END-IF
           DISPLAY MSG
           DISPLAY TL
           DISPLAY CNT
           STOP RUN.
