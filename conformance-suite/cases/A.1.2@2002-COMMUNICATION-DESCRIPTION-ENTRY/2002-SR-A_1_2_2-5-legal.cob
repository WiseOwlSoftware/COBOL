      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-5-legal
      *> rules: [2002-SR-A.1.2.2-5]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR5 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATA.
           05  FILLER PIC X(48) VALUE ALL "Q".
           05  FILLER PIC X(14) VALUE "26010112345678".
           05  FILLER PIC X(12) VALUE "TERMINAL0001".
           05  FILLER PIC X(4)  VALUE "0042".
           05  FILLER PIC X     VALUE "3".
           05  FILLER PIC XX    VALUE "00".
           05  FILLER PIC X(6)  VALUE "000007".
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT.
       01  IN-REC.
           05  R-QUEUE    PIC X(12).
           05  R-SUB1     PIC X(12).
           05  R-SUB2     PIC X(12).
           05  R-SUB3     PIC X(12).
           05  R-DATE     PIC X(6).
           05  R-TIME     PIC X(8).
           05  R-SOURCE   PIC X(12).
           05  R-LENGTH   PIC X(4).
           05  R-END-KEY  PIC X.
           05  R-STATUS   PIC XX.
           05  R-COUNT    PIC X(6).
       01  IN-ALL         PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-DATA TO IN-ALL.
           DISPLAY R-SOURCE.
           DISPLAY R-LENGTH.
           DISPLAY R-END-KEY.
           DISPLAY R-STATUS.
           DISPLAY R-COUNT.
           DISPLAY R-DATE.
           DISPLAY R-TIME.
           STOP RUN.
