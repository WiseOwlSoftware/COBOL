      *>--- conformance-case
      *> id: 2014-GR-14_9_26_3-13-2
      *> rules: [2014-GR-14.9.26.3-13]
      *> accept: [2014]
      *> requires: [2014-A.3-28, 2014-A.3-35]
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
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XS ASSIGN TO "d056cs.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SK
               COLLATING SEQUENCE IS REV
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD XS.
       01 Y-REC.
          05 SK PIC X.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XS.
           WRITE Y-REC FROM "Z".
           WRITE Y-REC FROM "M".
           CLOSE XS.
           OPEN EXTEND XS.
           WRITE Y-REC FROM "P".
           DISPLAY "P=" ST.
           WRITE Y-REC FROM "C".
           DISPLAY "C=" ST.
           CLOSE XS.
           OPEN INPUT XS.
           PERFORM UNTIL E = "Y"
               READ XS AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "K=" SK
               END-READ
           END-PERFORM.
           CLOSE XS.
           STOP RUN.
