      *>--- conformance-case
      *> id: GR-14_9_39_4-25
      *> rules: [GR-14.9.39.4-25, SR-8.10-T2.16, SR-8.10-T2.21,
      *>    2014-FMT-14.9.35.1, 2014-GR-14.9.35.3-25,
      *>    2014-SR-8.10-T1.35, 2014-SR-8.10-T1.40]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR25 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.3 SR28) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DATE-A PIC X(80).
       01 DATE-B PIC X(80).
       PROCEDURE DIVISION.
           SET LOCALE LC_TIME TO SYSTEM-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20240115") TO DATE-A
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20240115") TO DATE-B
           IF DATE-A = DATE-B
               DISPLAY "TIME KEPT"
           ELSE
               DISPLAY "TIME CHANGED"
           END-IF
           STOP RUN.
