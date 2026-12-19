      *>--- conformance-case
      *> id: 2002-GR-9_1_14-3
      *> rules: [2002-GR-9.1.14-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 GR3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> GR3: sharing with all other mode allows concurrent access
      *> through other file connectors specifying input, I-O, or extend
      *> mode; what the text leaves to the implementor, which this test
      *> does not show: B.3 24: 'The SHARING clause ... and the SHARING
      *> phrase on the OPEN statement are dependent on the capabilities
      *> of the processor'; 9.1.14 p4: 'The implementor shall specify
      *> which devices allow concurrent access'. So whether a second
      *> concurrent OPEN succeeds is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRALL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "SHRTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-W.
           SELECT FA ASSIGN TO "SHRTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
       DATA DIVISION.
       FILE SECTION.
       FD  FW.
       01  RW PIC X(4).
       FD  FA.
       01  RA PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-W PIC XX VALUE SPACES.
       01  ST-A PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FW
           MOVE "REC1" TO RW
           WRITE RW
           CLOSE FW
           OPEN INPUT SHARING WITH ALL OTHER FA
           DISPLAY "OPEN A " ST-A
           READ FA
           DISPLAY "A " ST-A " " RA
           CLOSE FA
           STOP RUN.
