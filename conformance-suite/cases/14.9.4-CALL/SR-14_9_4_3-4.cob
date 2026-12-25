      *>--- conformance-case
      *> id: SR-14_9_4_3-4
      *> rules: [SR-14.9.4.3-4, 2014-SR-14.9.4.2-4, FMT-14.9.4.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR4 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY CONTENT WS-A BY REFERENCE WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(5).
       01 LB PIC X(5).
       PROCEDURE DIVISION USING LA LB.
           DISPLAY LA
           MOVE "XXXXX" TO LA
           MOVE "YYYYY" TO LB
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
