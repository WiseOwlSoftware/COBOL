      *>--- conformance-case
      *> id: 2002-SR-12_3_4_2-6
      *> rules: [2002-SR-12.3.4.2-6, 2014-DOC-A.1-10,
      *>    2014-GR-12.4.4.3-3, 2014-GR-12.4.4.3-4, 2014-SR-12.4.4.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR6 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-71 (SR6: the TO phrase alone, USING alone, and both
      *> together are allowed; with both, the content of data-name-1
      *> names the file), shared at 2002 by 2002-DOC-B.1-52, not on the
      *> rule alone. Placed from written and run by inventory-2002 pilot
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR6TU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr6lit.dat" USING FN
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "sr6dn.dat"
               FILE STATUS IS GS.
           SELECT H ASSIGN TO "sr6lit.dat"
               FILE STATUS IS HS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       FD G.
       01 GR PIC X(4).
       FD H.
       01 HR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 HS PIC XX.
       01 FN PIC X(20) VALUE "sr6dn.dat".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OPEN F=" FS
           MOVE "ABCD" TO FR
           WRITE FR
           CLOSE F
           OPEN INPUT G
           DISPLAY "OPEN G=" GS
           READ G
           DISPLAY "READ G=" GS " " GR
           CLOSE G
           OPEN INPUT H
           DISPLAY "OPEN H=" HS
           STOP RUN.
