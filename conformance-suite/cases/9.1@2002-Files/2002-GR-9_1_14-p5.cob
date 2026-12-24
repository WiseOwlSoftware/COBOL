      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p5
      *> rules: [2002-GR-9.1.14-p5]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: 14.8.26.2 SR6:
      *> if the ALL phrase is specified, the LOCK MODE clause shall be
      *> specified in the file control entry; FA has SHARING WITH ALL
      *> OTHER and no LOCK MODE; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "SHRDATA"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE "HELLO" TO RA
           WRITE RA
           CLOSE FA
           OPEN INPUT FA
           READ FA
           DISPLAY "R " RA
           CLOSE FA
           STOP RUN.
