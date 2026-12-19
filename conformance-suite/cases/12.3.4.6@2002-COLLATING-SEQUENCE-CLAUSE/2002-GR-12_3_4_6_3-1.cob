      *>--- conformance-case
      *> id: 2002-GR-12_3_4_6_3-1
      *> rules: [2002-GR-12.3.4.6.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.3 GR1 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR1/GR2: the collating sequence referenced by
      *> alphabet-name-1 applies to alphanumeric record keys and is set
      *> by the OPEN that creates the file; what the text leaves to the
      *> implementor, which this test does not show: B.3 item 27 makes a
      *> key collating sequence whose alphabet is defined with literals
      *> depend on a processor that supports such alphabets for indexes.
      *> REV-AB is defined with literals, so the B-before-A order is not
      *> portable (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-27); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-AB IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXFILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               COLLATING SEQUENCE IS STD-AB.
       DATA DIVISION.
       FILE SECTION.
       FD  IXFILE.
       01  IX-REC.
           05 REC-KEY  PIC X.
           05 REC-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXFILE
           MOVE "B" TO REC-KEY
           MOVE "BRAVO" TO REC-DATA
           WRITE IX-REC
           MOVE "A" TO REC-KEY
           MOVE "ALPHA" TO REC-DATA
           WRITE IX-REC
           CLOSE IXFILE
           OPEN INPUT IXFILE
           READ IXFILE NEXT RECORD
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY REC-KEY " " REC-DATA
           END-READ
           READ IXFILE NEXT RECORD
               AT END DISPLAY "EOF2"
               NOT AT END DISPLAY REC-KEY " " REC-DATA
           END-READ
           CLOSE IXFILE
           STOP RUN.
