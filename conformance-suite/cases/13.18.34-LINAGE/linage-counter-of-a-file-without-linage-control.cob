      *>--- conformance-case
      *> id: linage-counter-of-a-file-without-linage-control
      *> rules: [GR-13.18.34.4-7, 2014-GR-13.18.34.3-7,
      *>    2002-GR-13.16.32.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of linage-counter-of-a-file-without-linage: the
      *> reference is qualified by P, whose entry has a LINAGE clause.
      *> After the OPEN statement the counter is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNOLNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LCNOLN1.TXT".
           SELECT P ASSIGN TO "LCNOLN2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  P LINAGE IS 9 LINES.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F P
           MOVE LINAGE-COUNTER OF P TO E
           DISPLAY "COUNTER " E
           CLOSE F P
           STOP RUN.
