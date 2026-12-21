      *>--- conformance-case
      *> id: GR-8_4_3_2_4-6
      *> rules: [GR-8.4.3.2.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.4 GR6 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 99.
       01 P2 PIC 99.
       01 RES PIC 99.
       PROCEDURE DIVISION USING BY VALUE P1 P2 RETURNING RES.
           COMPUTE RES = P1 * 10 + P2
           GOBACK.
       END FUNCTION ADDTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADDTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 R PIC 99.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ADDTWO(A + 1, A * 2)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINP.
