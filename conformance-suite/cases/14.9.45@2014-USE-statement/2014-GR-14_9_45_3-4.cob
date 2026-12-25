      *>--- conformance-case
      *> id: 2014-GR-14_9_45_3-4
      *> rules: [2014-GR-14.9.45.3-4, 2014-FMT-14.9.45.1,
      *>    2002-GR-14.8.45.3-4, GR-14.9.49.4-4, 2002-FMT-14.8.45.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.45.3 GR4 (USE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014:14.9.45.3 GR4b: G4C has no qualifying declarative (its
      *> own is ON OUTPUT); G4B, the next containing program, and G4A
      *> both have GLOBAL ones. G4B's are selected, for the file (at
      *> end, 10) and for the report group, although G4A's file one
      *> names the file. A search from the outermost program inwards
      *> displays OUTER-FILE and OUTER-REPORT for G4C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G4A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "g4a-gf.dat"
               FILE STATUS IS FS.
           SELECT RPT ASSIGN TO "g4a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  GF GLOBAL.
       01  GF-REC PIC X(4).
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FS PIC XX GLOBAL.
       REPORT SECTION.
       RD  R-1 IS GLOBAL.
       01  DET-1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON GF.
       A-D1-P.
           DISPLAY "OUTER-FILE " FS.
       A-D2 SECTION.
           USE GLOBAL BEFORE REPORTING DET-1.
       A-D2-P.
           DISPLAY "OUTER-REPORT".
       END DECLARATIVES.
       A-MAIN SECTION.
       A-1.
           OPEN OUTPUT GF
           CLOSE GF
           OPEN INPUT GF
           OPEN OUTPUT RPT
           INITIATE R-1
           CALL "G4B"
           CLOSE GF
           OPEN INPUT GF
           READ GF
           DISPLAY "A READ " FS
           GENERATE DET-1
           TERMINATE R-1
           CLOSE RPT GF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G4B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B-D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
       B-D1-P.
           DISPLAY "MIDDLE-FILE " FS.
       B-D2 SECTION.
           USE GLOBAL BEFORE REPORTING DET-1.
       B-D2-P.
           DISPLAY "MIDDLE-REPORT".
       END DECLARATIVES.
       B-MAIN SECTION.
       B-1.
           CALL "G4C"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G4C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       C-D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       C-D1-P.
           DISPLAY "C-NOT-QUALIFYING".
       END DECLARATIVES.
       C-MAIN SECTION.
       C-1.
           READ GF
           DISPLAY "C READ " FS
           GENERATE DET-1
           EXIT PROGRAM.
       END PROGRAM G4C.
       END PROGRAM G4B.
       END PROGRAM G4A.
