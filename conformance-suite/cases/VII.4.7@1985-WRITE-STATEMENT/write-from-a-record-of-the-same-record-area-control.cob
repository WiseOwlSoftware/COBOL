      *>--- conformance-case
      *> id: write-from-a-record-of-the-same-record-area-control
      *> rules: [2002-SR-14.8.47.2-4, 1985-SR-VII.4.7.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of write-from-a-record-of-the-same-record-area: the
      *> program has no SAME RECORD AREA clause, so G-REC has a storage
      *> area of its own (§1985:VII.4.7.3 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609WSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609wscf.dat".
           SELECT G ASSIGN TO "m609wscg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F G.
           MOVE "GREC" TO G-REC.
           WRITE F-REC FROM G-REC.
           CLOSE F G.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
