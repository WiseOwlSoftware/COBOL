      *>--- conformance-case
      *> id: global-record-qualified-by-a-redeclared-file-name
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-2, GR-8.4.6.2.6-p1,
      *>     GR-13.18.27.4-2, 1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-2,
      *>     1985-GR-X.4.6.4-2, 1985-GR-X.4.2.4-1, 2002-GR-8.4.5.1-1,
      *>     2002-GR-8.4.5.1-2, 2002-GR-8.4.5.1.5-p1, 2014-GR-8.4.5.1-1,
      *>     2014-GR-8.4.5.1-2, 2014-GR-8.4.5.1.5-p1, GR-13.4.5.4-3]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO 8.4.6.2.1: qualification is applied over the whole set of
      *> names, the contained program's own and the global names of the
      *> containing program, before the nearest is chosen. So a global
      *> record-name or LINAGE-COUNTER qualified by a file-name that
      *> the contained program declares again reaches the containing
      *> program's file: the program's own file of that name has no
      *> such record and no counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4scopq-o.dat".
           SELECT F2 ASSIGN TO "c4scopq-l.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(8).
       FD F2 IS GLOBAL LINAGE IS 20 LINES.
       01 L1 PIC X(8).
       PROCEDURE DIVISION.
       MP.
           OPEN OUTPUT F1 F2.
           CALL "C4SCOPQI".
           CLOSE F1 F2.
           OPEN INPUT F1.
           READ F1 AT END MOVE "(END)" TO R1
           END-READ.
           DISPLAY "OUTER " R1.
           CLOSE F1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SCOPQI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c4scopq-m.dat".
           SELECT F2 ASSIGN TO "c4scopq-n.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R2 PIC X(8).
       FD F2.
       01 L2 PIC X(8).
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MP.
           MOVE "TO-OUTER" TO R1.
           WRITE R1 OF F1.
           MOVE "LINE" TO L1.
           WRITE L1.
           MOVE LINAGE-COUNTER OF F2 TO N.
           IF N = 2
               DISPLAY "COUNTER OF F2 2"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM C4SCOPQI.
       END PROGRAM C4SCOPQ.
