      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-6
      *> rules: [2014-SR-12.4.4.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.2 SR6 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6DEV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO SR6DEVX USING FN
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "sr6named.dat"
               FILE STATUS IS GS.
           SELECT OPTIONAL H ASSIGN TO SR6DEVX
               FILE STATUS IS HS.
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
       01 GS PIC XX.
       01 HS PIC XX.
       01 FN PIC X(20) VALUE "sr6named.dat".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "OPEN F=" FS
           MOVE "ABCD" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT G
           READ G
           DISPLAY "READ G=" GS " " GR1
           CLOSE G
           OPEN INPUT H
           DISPLAY "OPEN H=" HS
           CLOSE H
           STOP RUN.
