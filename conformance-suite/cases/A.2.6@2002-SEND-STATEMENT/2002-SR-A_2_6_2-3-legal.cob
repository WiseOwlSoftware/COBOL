      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-3-legal
      *> rules: [2002-SR-A.2.6.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.2 SR3 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDSR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG       PIC X(10) VALUE "HELLO".
       01 END-IND   PIC 9 VALUE 3.
       01 GO-FLAG   PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IND=" END-IND
           IF GO-FLAG = 1
               MOVE 10 TO OUT-LEN
               SEND OUT-CD FROM MSG WITH END-IND
           END-IF
           MOVE 1 TO END-IND
           DISPLAY "IND=" END-IND
           STOP RUN.
