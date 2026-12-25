      *>--- conformance-case
      *> id: GR-14_9_36_4-6
      *> rules: [GR-14.9.36.4-6, GR-14.9.36.4-1, GR-14.9.36.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.4 GR6 (ROLLBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the UNDECIDED
      *> drafts (checked against the 2023 text, §2023:14.9.36.4 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-X PIC X EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "A" TO EXT-X
           COMMIT
           CALL "SUBPROG"
           DISPLAY EXT-X
           MOVE "C" TO EXT-X
           ROLLBACK
           DISPLAY EXT-X
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON EXT-X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-X PIC X EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "B" TO EXT-X
           GOBACK.
       END PROGRAM SUBPROG.
