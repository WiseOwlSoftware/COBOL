      *>--- conformance-case
      *> id: GR-14_9_36_4-5
      *> rules: [GR-14.9.36.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.36.4 GR5 (ROLLBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.36.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON EXT-A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-A PIC 9 EXTERNAL.
       01  EXT-A-E PIC X.
       PROCEDURE DIVISION.
           MOVE 1 TO EXT-A
           COMMIT
           CALL "SUBPROG"
           MOVE EXT-A TO EXT-A-E
           DISPLAY "B " EXT-A-E
           ROLLBACK
           MOVE EXT-A TO EXT-A-E
           DISPLAY "A " EXT-A-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-A PIC 9 EXTERNAL.
       PROCEDURE DIVISION.
           MOVE 5 TO EXT-A
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
