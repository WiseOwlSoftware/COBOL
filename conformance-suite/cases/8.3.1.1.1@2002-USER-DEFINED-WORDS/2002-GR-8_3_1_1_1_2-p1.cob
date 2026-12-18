      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_2-p1
      *> rules: [2002-GR-8.3.1.1.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.2 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDNAME1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 IN-AREA.
          02 IN-QUEUE      PIC X(12).
          02 IN-SUBQ-1     PIC X(12).
          02 IN-SUBQ-2     PIC X(12).
          02 IN-SUBQ-3     PIC X(12).
          02 IN-DATE       PIC 9(6).
          02 IN-TIME       PIC 9(8).
          02 IN-SOURCE     PIC X(12).
          02 IN-TEXT-LEN   PIC 9(4).
          02 IN-END-KEY    PIC X.
          02 IN-STATUS     PIC XX.
          02 IN-MSG-COUNT  PIC 9(6).
       PROCEDURE DIVISION.
           MOVE "QUEUE-A" TO IN-QUEUE
           MOVE 42 TO IN-TEXT-LEN
           MOVE "00" TO IN-STATUS
           DISPLAY IN-QUEUE
           DISPLAY IN-TEXT-LEN
           DISPLAY IN-STATUS
           STOP RUN.
