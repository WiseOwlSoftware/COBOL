      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-3
      *> rules: [2002-GR-14.8.37.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR3 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: "The execution of the START statement does
      *> not detect, acquire, or release record locks." Showing this
      *> needs a record lock held through a second connector; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 28: "The LOCK MODE clause in the file control entry
      *> and all of the record locking phrases ... are dependent on the
      *> capability of the processor." Item 24 does the same for
      *> SHARING, so whether the lock exists is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * START IS ACCEPTED AND POSITIONS WITHOUT ANY LOCKING PHRASES
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STFILE2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F1-KEY
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05 F1-KEY  PIC X.
           05 F1-DATA PIC X.
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A1" TO F1-REC
           WRITE F1-REC
           MOVE "B2" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           MOVE "B" TO F1-KEY
           START F1 KEY IS EQUAL TO F1-KEY
           DISPLAY "START " FS1
           READ F1 NEXT RECORD
           DISPLAY "READ " F1-REC
           CLOSE F1
           STOP RUN.
