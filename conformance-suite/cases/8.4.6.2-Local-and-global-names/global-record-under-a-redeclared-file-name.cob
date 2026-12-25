      *>--- conformance-case
      *> id: global-record-under-a-redeclared-file-name
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-2, GR-8.4.6.2.1-3,
      *>     GR-8.4.6.2.6-p1, GR-13.18.27.4-2, 1985-GR-X.1.3.8.2-1,
      *>     1985-GR-X.1.3.8.2-2, 1985-GR-X.1.3.8.2-3,
      *>     1985-GR-X.4.6.4-2, 1985-GR-X.4.2.4-1, 2002-GR-8.4.5.1-1,
      *>     2002-GR-8.4.5.1-2, 2002-GR-8.4.5.1.5-p1, 2014-GR-8.4.5.1-1,
      *>     2014-GR-8.4.5.1-2, 2014-GR-8.4.5.1.5-p1,
      *>    2002-GR-8.4.5.1-3, 2014-GR-8.4.5.1-3, GR-13.4.5.4-3]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35, A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 8.4.6.2.1 and 13.18.27.4 GR2: a contained program that
      *> declares a file of its own under the file-name of a global
      *> file still sees that file's global record-names. Each WRITE
      *> and REWRITE goes to the file that describes the record, the
      *> USE procedure selected is that file's, and LINAGE-COUNTER is
      *> the counter of the file that has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4scope-o.dat".
           SELECT F2 ASSIGN TO "c4scope-l.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(8).
       FD F2 IS GLOBAL LINAGE IS 20 LINES.
       01 L1 PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           DISPLAY "USE OF THE OUTER FILE".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END MOVE "(END)" TO R1
           END-READ.
           DISPLAY "OUTER " R1.
           CLOSE F1.
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN OUTPUT F1 F2.
           MOVE "OUTER--1" TO R1.
           WRITE R1.
           CALL "C4SCOPEM".
           CLOSE F1 F2.
           OPEN INPUT F1.
           PERFORM 3 TIMES
               READ F1 AT END MOVE "(END)" TO R1
               END-READ
               DISPLAY "OUTER " R1
           END-PERFORM.
           CLOSE F1.
           OPEN I-O F1.
           READ F1 AT END MOVE "(END)" TO R1
           END-READ.
           CALL "C4SCOPER".
           DISPLAY "NOT REACHED".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4scope-m.dat".
           SELECT F2 ASSIGN TO "c4scope-n.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R2 PIC X(8).
       FD F2.
       01 L2 PIC X(8).
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MP.
           OPEN OUTPUT F1.
           MOVE "MIDDLE-1" TO R2.
           WRITE R2.
           CALL "C4SCOPED".
           MOVE "MID--OUT" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           PERFORM 2 TIMES
               READ F1 AT END MOVE "(END)" TO R2
               END-READ
               DISPLAY "MIDDLE " R2
           END-PERFORM.
           CLOSE F1.
           MOVE "LINE" TO L1.
           WRITE L1.
           MOVE LINAGE-COUNTER TO N.
           IF N = 2
               DISPLAY "COUNTER 2"
           END-IF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPED.
       PROCEDURE DIVISION.
       DP.
           MOVE "DEEP-OUT" TO R1.
           WRITE R1.
           MOVE "DEEP-MID" TO R2.
           WRITE R2.
           EXIT PROGRAM.
       END PROGRAM C4SCOPED.
       END PROGRAM C4SCOPEM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4scope-r.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R3 PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D3P.
           DISPLAY "USE OF THE INNER FILE".
           STOP RUN.
       END DECLARATIVES.
       N SECTION.
       NP.
           MOVE "REWRITTN" TO R1.
           REWRITE R1.
           REWRITE R1.
           EXIT PROGRAM.
       END PROGRAM C4SCOPER.
       END PROGRAM C4SCOPE.
