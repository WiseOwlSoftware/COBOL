      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-10
      *> rules: [2002-GR-14.8.33.3-10, 2014-GR-14.9.33.3-10,
      *>    2014-GR-14.9.33.3-14]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.3-29, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR10 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.33.3 GR10: F-A holds record 2 locked; F-B's REWRITE
      *> of record 2 meets a record operation conflict (I-O status 51),
      *> the record is not rewritten and F-B's file position indicator
      *> is unchanged, so READ NEXT returns record 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "perwf.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS A-KEY
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "perwf.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-KEY PIC 9(4).
       01 B-KEY PIC 9(4).
       01 A-ST  PIC XX.
       01 B-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-B.
           MOVE 1 TO B-KEY. MOVE "ALPHA" TO B-REC. WRITE B-REC.
           MOVE 2 TO B-KEY. MOVE "BRAVO" TO B-REC. WRITE B-REC.
           MOVE 3 TO B-KEY. MOVE "CHARL" TO B-REC. WRITE B-REC.
           CLOSE F-B.
           OPEN I-O F-A. DISPLAY "OPENA=" A-ST.
           OPEN I-O F-B. DISPLAY "OPENB=" B-ST.
           READ F-B NEXT. DISPLAY "N1=" B-ST " " B-REC " " B-KEY.
           READ F-B NEXT. DISPLAY "N2=" B-ST " " B-REC " " B-KEY.
           MOVE 2 TO A-KEY. READ F-A WITH LOCK.
           DISPLAY "LOCKA=" A-ST.
           MOVE "ZULU " TO B-REC. REWRITE B-REC.
           DISPLAY "REWB=" B-ST.
           READ F-B NEXT. DISPLAY "N3=" B-ST " " B-REC " " B-KEY.
           UNLOCK F-A.
           MOVE 2 TO A-KEY. READ F-A.
           DISPLAY "R2=" A-ST " " A-REC.
           CLOSE F-A. CLOSE F-B.
           STOP RUN.
