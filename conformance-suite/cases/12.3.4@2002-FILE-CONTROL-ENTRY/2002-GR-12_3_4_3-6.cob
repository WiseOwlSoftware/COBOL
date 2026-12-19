      *>--- conformance-case
      *> id: 2002-GR-12_3_4_3-6
      *> rules: [2002-GR-12.3.4.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR6 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6: if no COLLATING SEQUENCE clause is specified,
      *> the collating sequence for alphanumeric record keys is the
      *> native alphanumeric collating sequence; what the text leaves to
      *> the implementor, which this test does not show: GR6 puts record
      *> keys in the native alphanumeric collating sequence, whose order
      *> the implementor defines. The sequential READ NEXT order AAA,
      *> BBB, CCC is that native order, which the 2002 text leaves open.
      *> A STANDARD-1 program sequence cannot fix it, since GR6 ignores
      *> it (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-52); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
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
           MOVE "CCC" TO IKEY
           MOVE "THIRD" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           MOVE "AAA" TO IKEY
           MOVE "FIRST" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           MOVE "BBB" TO IKEY
           MOVE "SECND" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "BBB" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY IKEY " " IDATA
           END-READ
           MOVE "AAA" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY IKEY " " IDATA
           END-READ
           CLOSE IFILE
           STOP RUN.
