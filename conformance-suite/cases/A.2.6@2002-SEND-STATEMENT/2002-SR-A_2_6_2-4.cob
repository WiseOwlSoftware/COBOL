      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-4
      *> rules: [2002-SR-A.2.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR4 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEND-FLAG    PIC 9 VALUE 0.
       01 MSG-TEXT     PIC X(10) VALUE "HELLO".
       01 LINE-CT      PIC 9(2) VALUE 2.
       01 OUT-COUNT    PIC 9(4).
       01 OUT-LEN      PIC 9(4).
       01 OUT-STATUS   PIC XX.
       01 OUT-ERR      PIC X.
       01 OUT-DEST     PIC X(12).
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SEND-FLAG = 1
               SEND OUT-CD FROM MSG-TEXT WITH EMI
                   AFTER ADVANCING LINE-CT LINES
           END-IF
           DISPLAY LINE-CT
           DISPLAY "DONE"
           STOP RUN.
