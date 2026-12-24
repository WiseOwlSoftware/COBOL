      *>--- conformance-case
      *> id: suite14_open_without_sharing
      *> rules: [GR-14.9.27.4-18, GR-14.9.27.4-23,
      *>    2002-GR-14.8.26.3-16, 2002-GR-14.8.26.3-22,
      *>    2014-GR-14.9.26.3-16, 2014-GR-14.9.26.3-22, 2014-GR-9.1.14-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-18, 2002-B.3-28, 2014-A.3-26,
      *>    2014-A.3-28, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> Two file connectors for one physical file, with no SHARING
      *> clause and no SHARING phrase. The implementor defines the
      *> sharing mode (§2014:9.1.14, §2014:14.9.26.3 GR22,
      *> §2023:14.9.27.4 GR23), so the two are never open together: each
      *> OPEN is then successful in every sharing mode.
      *> OPEN OUTPUT creates the file with no records (§2014:14.9.26.3
      *> GR16): after the second one the first READ is at end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OPNS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "s14dshr.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "s14dshr.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-A.
       01  A-REC PIC X(5).
       FD  F-B.
       01  B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  A-ST PIC XX.
       01  B-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-A.
           DISPLAY "A OUTPUT " A-ST.
           MOVE "AAAAA" TO A-REC.
           WRITE A-REC.
           CLOSE F-A.
           OPEN I-O F-B.
           DISPLAY "B I-O " B-ST.
           READ F-B AT END DISPLAY "B AT END"
               NOT AT END DISPLAY "B READ " B-REC
           END-READ.
           CLOSE F-B.
           OPEN OUTPUT F-B.
           DISPLAY "B OUTPUT " B-ST.
           CLOSE F-B.
           OPEN INPUT F-A.
           READ F-A AT END DISPLAY "A AT END " A-ST
               NOT AT END DISPLAY "A READ " A-REC
           END-READ.
           CLOSE F-A.
           STOP RUN.
