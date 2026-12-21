      *>--- conformance-case
      *> id: GR-14_9_39_4-26
      *> rules: [GR-14.9.39.4-26]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR26 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSAVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVED-LOC USAGE POINTER VALUE NULL.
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
