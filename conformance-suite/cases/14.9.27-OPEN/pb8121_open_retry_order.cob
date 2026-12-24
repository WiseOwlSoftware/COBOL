      *>--- conformance-case
      *> id: pb8121_open_retry_order
      *> rules: [GR-14.9.27.4-20, 2002-GR-14.8.26.3-19,
      *>    2014-GR-14.9.26.3-19]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.27.4 GR20 (2002 14.8.26.3 GR19,
      *> 2014 14.9.26.3 GR19): several file-names give the results of
      *> a separate OPEN statement for each, in the order specified,
      *> and each has the retry-phrase. So the function of the phrase
      *> is activated for each file, and for F-B it reads the I-O
      *> status 00 that the OPEN of F-A stored.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8121OPF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ST PIC XX.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-ST RETURNING L-N.
           DISPLAY "RETRY READS " L-ST
           MOVE 1 TO L-N
           GOBACK.
       END FUNCTION PB8121OPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121OP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8121OPF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb8121opa.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb8121opb.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX VALUE "AA".
       01 B-ST PIC XX VALUE "BB".
       PROCEDURE DIVISION.
           OPEN OUTPUT RETRY PB8121OPF(A-ST) TIMES F-A F-B
           CLOSE F-A F-B
           DISPLAY "STATUS " A-ST " " B-ST
           STOP RUN.
       END PROGRAM PB8121OP.
