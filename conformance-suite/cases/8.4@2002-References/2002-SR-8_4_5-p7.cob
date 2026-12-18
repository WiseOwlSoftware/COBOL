      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p7
      *> rules: [2002-SR-8.4.5-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p7 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC.
          05 IN-QUEUE   PIC X(12).
          05 IN-SUBQ1   PIC X(12).
          05 IN-SUBQ2   PIC X(12).
          05 IN-SUBQ3   PIC X(12).
          05 IN-DATE    PIC 9(6).
          05 IN-TIME    PIC 9(8).
          05 IN-SOURCE  PIC X(12).
          05 IN-LENGTH  PIC 9(4).
          05 IN-ENDKEY  PIC X.
          05 IN-STATUS  PIC XX.
          05 IN-COUNT   PIC 9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QUEUE-ALPHA1" TO IN-QUEUE
           IF W-FLAG = "Y"
               ACCEPT CD-IN MESSAGE COUNT
           END-IF
           DISPLAY IN-QUEUE
           DISPLAY "CD REFERENCED IN OWN ELEMENT"
           STOP RUN.
