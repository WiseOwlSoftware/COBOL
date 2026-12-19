      *>--- conformance-case
      *> id: GR-14_9_4_4-7
      *> rules: [GR-14.9.4.4-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.4 GR7 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.4.4 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LN RETURNING LR.
       END PROGRAM SUBPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 5.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-N-E PIC ZZZ9.
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" AS SUBPP USING BY REFERENCE WS-N
               RETURNING WS-R
           END-CALL
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           MOVE WS-R TO WS-R-E
           DISPLAY "R=" WS-R-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LN RETURNING LR.
           ADD 1 TO LN
           COMPUTE LR = LN * 2
           GOBACK.
       END PROGRAM SUBP.
