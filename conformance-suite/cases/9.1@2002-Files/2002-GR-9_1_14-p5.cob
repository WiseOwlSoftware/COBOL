      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p5
      *> rules: [2002-GR-9.1.14-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> p5: before access to a shared physical file is allowed through
      *> an OPEN statement, the sharing mode and the open mode shall be
      *> allowed by all other file connectors; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 24:
      *> the SHARING clause and the SHARING phrase on OPEN 'are
      *> dependent on the capabilities of the processor'. 9.1.14 p4:
      *> 'The implementor shall specify which devices allow concurrent
      *> access'. So whether FB's OPEN succeeds is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "SHRDATA"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER.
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
