      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p2-2
      *> rules: [2002-GR-9.1.3-p2, 2014-GR-9.1.3-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p2: a file connector contains "information about
      *> the file position indicator, the key of reference, the I-O
      *> status value". Two connectors on one indexed file, one
      *> sequential by the prime key and one dynamic by the alternate
      *> key, read in turn: each keeps its own position, key of
      *> reference and I-O status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONATT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "CONATT.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KA
               ALTERNATE RECORD KEY IS AA
               FILE STATUS IS SA.
           SELECT FB ASSIGN TO "CONATT.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS KB
               ALTERNATE RECORD KEY IS AB
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA.
           05 KA PIC X.
           05 AA PIC X.
       FD  FB.
       01  RB.
           05 KB PIC X.
           05 AB PIC X.
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "1Z" TO RA
           WRITE RA
           MOVE "2Y" TO RA
           WRITE RA
           MOVE "3X" TO RA
           WRITE RA
           CLOSE FA
           OPEN INPUT FA
           OPEN INPUT FB
           MOVE LOW-VALUE TO AB
           START FB KEY IS GREATER THAN AB
               INVALID KEY DISPLAY "INV"
           END-START
           READ FA AT END CONTINUE END-READ
           DISPLAY "A=" RA " " SA
           READ FB NEXT AT END CONTINUE END-READ
           DISPLAY "B=" RB " " SB
           READ FA AT END CONTINUE END-READ
           DISPLAY "A=" RA " " SA
           READ FB NEXT AT END CONTINUE END-READ
           DISPLAY "B=" RB " " SB
           READ FA AT END CONTINUE END-READ
           DISPLAY "A=" RA " " SA
           READ FA AT END CONTINUE END-READ
           DISPLAY "A END " SA " B " SB
           READ FB NEXT AT END CONTINUE END-READ
           DISPLAY "B=" RB " " SB " A " SA
           CLOSE FA FB
           STOP RUN.
