      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-7
      *> rules: [2014-SR-12.4.4.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.2 SR7 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7GRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN USING WS-GRP
               FILE STATUS IS FS.
           SELECT N ASSIGN TO "s7names.dat"
               FILE STATUS IS NS.
           SELECT G ASSIGN USING N-NAME
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       FD N.
       01 N-REC.
          05 N-NAME PIC X(12).
       FD G.
       01 GR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 NS PIC XX.
       01 GS PIC XX.
       01 WS-GRP.
          05 G1 PIC X(4).
          05 G2 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "s7grp.dat" TO WS-GRP
           OPEN OUTPUT F
           MOVE "GRUP" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "F=" FS " " FR
           CLOSE F
           OPEN OUTPUT N
           MOVE "s7grp.dat" TO N-NAME
           OPEN INPUT G
           READ G
           DISPLAY "G=" GS " " GR1
           CLOSE G N
           STOP RUN.
