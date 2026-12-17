      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-7
      *> rules: [2002-GR-14.8.6.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR7 (CLOSE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "FA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FB ASSIGN TO "FB.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FA FB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(5).
       FD  FB.
       01  RB PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT FA FB.
           CLOSE FA.
           MOVE "HELLO" TO RA.
           DISPLAY RB.
           CLOSE FB.
           STOP RUN.
