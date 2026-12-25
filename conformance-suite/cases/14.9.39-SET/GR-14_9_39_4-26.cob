      *>--- conformance-case
      *> id: GR-14_9_39_4-26
      *> rules: [GR-14.9.39.4-26, 2014-FMT-14.9.35.1,
      *>    2014-GR-14.9.35.3-26, FMT-14.9.39.2, GR-14.9.39.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR26 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.63.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSAVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVED-LOC USAGE POINTER.
       PROCEDURE DIVISION.
           SET SAVED-LOC TO LOCALE LC_ALL
           IF SAVED-LOC NOT = NULL
               DISPLAY "SAVED"
           ELSE
               DISPLAY "NULL"
           END-IF
           SET LOCALE LC_ALL TO SAVED-LOC
           DISPLAY "RESTORED"
           STOP RUN.
