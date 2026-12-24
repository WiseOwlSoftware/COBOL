      *>--- conformance-case
      *> id: 2002-GR-9_1_7_3-p2-2
      *> rules: [2002-GR-9.1.7.3-p2, 2014-GR-9.1.7.3-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.3 p2 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PKCHG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "gr9173p2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "001" TO IKEY
           MOVE "AAAAA" TO IDATA
           WRITE IREC
           MOVE "002" TO IKEY
           MOVE "BBBBB" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN I-O IFILE
           READ IFILE
           MOVE "009" TO IKEY
           REWRITE IREC
           DISPLAY "CHANGED KEY " FS
           CLOSE IFILE
           OPEN I-O IFILE
           READ IFILE
           MOVE "XXXXX" TO IDATA
           REWRITE IREC
           DISPLAY "SAME KEY " FS
           CLOSE IFILE
           OPEN INPUT IFILE
           READ IFILE
           DISPLAY IREC
           READ IFILE
           DISPLAY IREC
           CLOSE IFILE
           STOP RUN.
