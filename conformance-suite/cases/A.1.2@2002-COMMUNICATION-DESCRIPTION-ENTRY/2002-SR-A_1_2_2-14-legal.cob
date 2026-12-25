      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-14-legal
      *> rules: [2002-SR-A.1.2.2-14, 2002-GR-A.1.2.3-28]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR14 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDREC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD IOCD FOR I-O.
       01 IO-REC-1.
          05 R1-DATE    PIC X(6)  VALUE "240101".
          05 R1-TIME    PIC X(8)  VALUE "12000000".
          05 R1-TERM    PIC X(12) VALUE "TERMINAL0001".
          05 R1-LEN     PIC X(4)  VALUE "0010".
          05 R1-ENDKEY  PIC X(1)  VALUE "3".
          05 R1-STATUS  PIC X(2)  VALUE "00".
       01 IO-REC-2.
          05 R2-HEAD    PIC X(6).
          05 R2-REST    PIC X(27).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY IO-REC-2
           MOVE "ABCDEF" TO R2-HEAD
           DISPLAY R1-DATE
           DISPLAY R2-REST
           STOP RUN.
