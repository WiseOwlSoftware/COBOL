      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-15
      *> rules: [2002-GR-14.8.47.3-15]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR15 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: RETRY controls WRITE "for files opened for
      *> file sharing for the case where resources needed to write a
      *> record are locked by another run unit"; what the text leaves to
      *> the implementor, which this test does not show: B.3 items 24
      *> and 28: SHARING and LOCK MODE "are dependent on the
      *> capabilities of the processor". Whether sharing or locking
      *> exists at all is open, and no lock by another run unit can
      *> arise in one program (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRRETRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "WRRETRY.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SF-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SF
           MOVE "FIRST" TO SF-REC
           WRITE SF-REC RETRY 3 TIMES
           DISPLAY "WRITE " WS-ST
           CLOSE SF
           OPEN INPUT SF
           READ SF
           DISPLAY "READ " WS-ST " " SF-REC
           CLOSE SF
           STOP RUN.
