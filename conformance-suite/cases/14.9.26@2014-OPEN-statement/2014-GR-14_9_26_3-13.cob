      *>--- conformance-case
      *> id: 2014-GR-14_9_26_3-13
      *> rules: [2014-GR-14.9.26.3-13]
      *> accept: [2014]
      *> requires: [2014-A.3-25, 2014-A.3-26, 2014-A.3-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.26.3 GR13 (OPEN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RD1 ASSIGN TO "d056rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KD FILE STATUS IS SD1.
           SELECT RS1 ASSIGN TO "d056rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KS FILE STATUS IS SS1.
           SELECT XD ASSIGN TO "d056ix.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS SXD.
           SELECT XS ASSIGN TO "d056ix.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SK FILE STATUS IS SXS.
       DATA DIVISION.
       FILE SECTION.
       FD RD1.
       01 D-REC PIC X(4).
       FD RS1.
       01 S-REC PIC X(4).
       FD XD.
       01 X-REC.
          05 XK PIC X(4).
       FD XS.
       01 Y-REC.
          05 SK PIC X(4).
       WORKING-STORAGE SECTION.
       01 KD PIC 9(4).
       01 KS PIC 9(4).
       01 SD1 PIC XX.
       01 SS1 PIC XX.
       01 SXD PIC XX.
       01 SXS PIC XX.
       01 KE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RD1.
           MOVE 1 TO KD.
           WRITE D-REC FROM "R001".
           MOVE 2 TO KD.
           WRITE D-REC FROM "R002".
           MOVE 3 TO KD.
           WRITE D-REC FROM "R003".
           CLOSE RD1.
           OPEN I-O RD1.
           MOVE 3 TO KD.
           DELETE RD1.
           CLOSE RD1.
           OPEN EXTEND RS1.
           WRITE S-REC FROM "R00N".
           MOVE KS TO KE.
           DISPLAY "REL=" SS1 " " KE.
           CLOSE RS1.
           OPEN OUTPUT XD.
           WRITE X-REC FROM "K002".
           WRITE X-REC FROM "K008".
           CLOSE XD.
           OPEN I-O XD.
           MOVE "K008" TO XK.
           DELETE XD.
           CLOSE XD.
           OPEN EXTEND XS.
           WRITE Y-REC FROM "K005".
           DISPLAY "IX=" SXS.
           CLOSE XS.
           STOP RUN.
