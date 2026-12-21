      *>--- conformance-case
      *> id: GR-14_9_39_4-25
      *> rules: [GR-14.9.39.4-25]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR25 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SAVE-A PIC X(256).
       01 SAVE-B PIC X(256).
       PROCEDURE DIVISION.
           SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
           SET SAVE-A TO LOCALE LC_COLLATE
           SET LOCALE LC_TIME TO USER-DEFAULT
           SET SAVE-B TO LOCALE LC_COLLATE
           IF SAVE-A = SAVE-B
               DISPLAY "COLLATE KEPT"
           ELSE
               DISPLAY "COLLATE CHANGED"
           END-IF
           STOP RUN.
