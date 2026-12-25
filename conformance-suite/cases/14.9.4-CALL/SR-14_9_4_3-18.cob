      *>--- conformance-case
      *> id: SR-14_9_4_3-18
      *> rules: [SR-14.9.4.3-18, 2014-SR-14.9.4.2-18, 2014-FMT-12.3.7.1,
      *>    FMT-12.3.8.2, GR-13.7.4-3, 2014-GR-13.7.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR18 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.4.3 SR18) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG-P AS "SUBPROG" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) BINARY.
       01 LR PIC 9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LV RETURNING LR.
       END PROGRAM SUBPROG-P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROG-P AS "SUBPROG".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-V PIC 9(4) BINARY VALUE 7.
       01 WS-R PIC 9(4) BINARY VALUE 0.
       01 WS-D PIC 9(4).
       01  WS-D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL SUBPROG-P USING BY VALUE WS-V
                RETURNING WS-R
           END-CALL
           MOVE WS-V TO WS-D
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           MOVE WS-R TO WS-D
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG AS "SUBPROG".
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) BINARY.
       01 LR PIC 9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LV RETURNING LR.
           ADD 1 TO LV
           COMPUTE LR = LV * 2
           GOBACK.
       END PROGRAM SUBPROG.
