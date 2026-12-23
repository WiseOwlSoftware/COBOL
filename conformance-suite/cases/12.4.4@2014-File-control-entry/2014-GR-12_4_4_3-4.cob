      *>--- conformance-case
      *> id: 2014-GR-12_4_4_3-4
      *> rules: [2014-GR-12.4.4.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR4 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G34C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g34lit.dat" USING WS-N
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "g34a.dat"
               FILE STATUS IS FS.
           SELECT H ASSIGN TO "g34word.txt"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       FD G.
       01 GR1 PIC X(4).
       FD H.
       01 HR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 WS-N PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "   g34a.dat" TO WS-N
           OPEN OUTPUT F
           DISPLAY "SPACED " FS
           MOVE "AAAA" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT G
           READ G
           DISPLAY "G " FS " " GR1
           CLOSE G
           MOVE "G34WORD" TO WS-N
           OPEN OUTPUT F
           MOVE "WWWW" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT H
           READ H
           DISPLAY "H " FS " " HR
           CLOSE H
           MOVE SPACES TO WS-N
           OPEN OUTPUT F
           DISPLAY "BLANK " FS
           MOVE X"01" TO WS-N
           OPEN OUTPUT F
           DISPLAY "CONTROL " FS
           STOP RUN.
