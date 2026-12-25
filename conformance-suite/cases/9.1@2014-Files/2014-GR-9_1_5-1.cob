      *>--- conformance-case
      *> id: 2014-GR-9_1_5-1
      *> rules: [2014-GR-9.1.5-1, 2014-GR-9.1.3-p3, 2002-GR-9.1.5-1,
      *>    GR-9.1.5-1, 2002-GR-13.16.20.3-2, 2014-GR-13.18.22.3-2,
      *>    GR-13.18.22.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.1.5 GR1 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r8 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNW915.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g915fn.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-REC PIC X(4).
       LINKAGE SECTION.
       01 L-R PIC 9.
       PROCEDURE DIVISION RETURNING L-R.
       F-P.
           MOVE "FUNC" TO XF-REC.
           WRITE XF-REC.
           MOVE 1 TO L-R.
           GOBACK.
       END FUNCTION FNW915.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P915FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNW915.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g915fn.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           MOVE "MAIN" TO XF-REC.
           WRITE XF-REC.
           COMPUTE N = FUNCTION FNW915.
           CLOSE XF.
           OPEN INPUT XF.
           READ XF. DISPLAY XF-REC.
           READ XF. DISPLAY XF-REC.
           CLOSE XF.
           STOP RUN.
       END PROGRAM P915FN.
