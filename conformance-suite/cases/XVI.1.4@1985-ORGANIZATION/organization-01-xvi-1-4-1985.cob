      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_1_4_3-1
      *> rules: [1985-GR-XVI.1.4.3-1, 1985-GR-XVI.1.1-p2]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.4.3 GR1 (ORGANIZATION). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 1985 audit's drafts pass (a draft that
      *> mismatched on an older build, re-run to MATCH with its
      *> expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-S SECTION 10.
       M1.
           MOVE 0 TO CNT.
       BACK-S SECTION 10.
       B1.
           DISPLAY "BACK".
       IND-S SECTION 50.
       I1.
           ADD 1 TO CNT.
           IF CNT > 2 GO TO F1.
       I2.
           GO TO I3.
       I3.
           DISPLAY "INITIAL".
           ALTER I2 TO PROCEED TO I4.
           GO TO I2.
       I4.
           DISPLAY "ALTERED".
           GO TO B1.
       FIN-S SECTION 10.
       F1.
           EXIT PROGRAM.
       END PROGRAM SEGTST.
      *>--- test
      *> id: 1985-GR-XVI_1_4_3-2
      *> rules: [1985-GR-XVI.1.4.3-2]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.4.3 GR2 (ORGANIZATION). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 1985 audit's drafts pass (a draft that
      *> mismatched on an older build, re-run to MATCH with its
      *> expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSORT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY PIC X(5).
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       MAIN-1.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       OUT-PROC SECTION.
       OP-1.
           RETURN SORT-FILE AT END GO TO OP-EXIT.
           GO TO OP-1.
       OP-EXIT.
           EXIT.
       IN-PROC SECTION 60.
       IP-START.
           GO TO IP-FIRST.
       IP-FIRST.
           DISPLAY "FIRST".
           MOVE "AAAAA" TO SORT-KEY.
           RELEASE SORT-REC.
           ALTER IP-START TO PROCEED TO IP-LATER.
           GO TO IP-EXIT.
       IP-LATER.
           DISPLAY "LATER".
           MOVE "BBBBB" TO SORT-KEY.
           RELEASE SORT-REC.
       IP-EXIT.
           EXIT.
       END PROGRAM SEGSORT.
