      *>--- conformance-case
      *> id: SR-12_3_8_3-14
      *> rules: [SR-12.3.8.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR14 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * PROTOTYPE FOR ADDONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDONE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       END PROGRAM ADDONE.
      * MAIN PROGRAM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADDONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 41.
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL ADDONE USING W
           MOVE W TO W-E
           DISPLAY W-E
           CALL ADDONE USING W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINPROG.
      * ACTUAL ADDONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
           ADD 1 TO N
           GOBACK.
       END PROGRAM ADDONE.
