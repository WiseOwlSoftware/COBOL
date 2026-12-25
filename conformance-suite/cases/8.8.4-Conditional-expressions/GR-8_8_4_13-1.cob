      *>--- conformance-case
      *> id: GR-8_8_4_13-1
      *> rules: [GR-8.8.4.13-1, GR-8.8.4.9-p1, GR-8.8.4.11.1-p1,
      *>    GR-8.8.4.9-T1.3, 2014-GR-8.8.4.3-1, 2014-GR-8.8.4.2-T1.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.13 GR1 (Conditional expressions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BUMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           MOVE 1 TO R
           GOBACK.
       END FUNCTION BUMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHORTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BUMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) EXTERNAL.
       01 A PIC 9 VALUE 1.
       01  CNT-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 0 TO CNT
           IF A = 1 OR FUNCTION BUMP ( ) = 1
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF A = 2 AND FUNCTION BUMP ( ) = 1
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           IF A = 2 OR FUNCTION BUMP ( ) = 1
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
       END PROGRAM SHORTC.
