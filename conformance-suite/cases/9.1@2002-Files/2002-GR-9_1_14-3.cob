      *>--- conformance-case
      *> id: 2002-GR-9_1_14-3
      *> rules: [2002-GR-9.1.14-3]
      *> accept: [2002]
      *> requires: [2002-B.3-24, 2002-B.3-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the second concurrent OPEN (FB while FA is open
      *> on the same physical file) succeeds only on a device that
      *> allows concurrent access, which the implementor specifies
      *> (§2002:9.1.14 p4), and the status an OPEN gets on another
      *> device is not fixed by the text; the rule has no observable
      *> effect without a second concurrent connector, so no portable
      *> rewrite keeps it.
      *> §2002:9.1.14 GR3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: 12.3.4.8.3 GR4:
      *> 'If the AUTOMATIC phrase is specified... Records are locked
      *> when any READ statement is executed.' READ FB of the record FA
      *> locked gets status 51, not 00; by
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
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "SHRTEST"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FW.
       01  RW PIC X(4).
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-W PIC XX VALUE SPACES.
       01  ST-A PIC XX VALUE SPACES.
       01  ST-B PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FW
           MOVE "REC1" TO RW
           WRITE RW
           CLOSE FW
           OPEN INPUT SHARING WITH ALL OTHER FA
           DISPLAY "OPEN A " ST-A
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "OPEN B " ST-B
           READ FA
           DISPLAY "A " ST-A " " RA
           READ FB
           DISPLAY "B " ST-B " " RB
           CLOSE FA
           CLOSE FB
           STOP RUN.
