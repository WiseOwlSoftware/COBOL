      *>--- conformance-case
      *> id: GR-14_9_39_4-27
      *> rules: [GR-14.9.39.4-27, DOC-A.4.9-9, 2014-FMT-14.9.35.1,
      *>    FMT-14.9.39.2, 2014-GR-14.9.35.3-27]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR27 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.63.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETLOC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 P USAGE POINTER.
000600 PROCEDURE DIVISION.
000700     IF P = NULL
000800         DISPLAY "BEFORE NULL"
000900     ELSE
001000         DISPLAY "BEFORE NOT NULL"
001100     END-IF
001200     SET P TO LOCALE USER-DEFAULT
001300     IF P NOT = NULL
001400         DISPLAY "SAVED"
001500     ELSE
001600         DISPLAY "NOT SAVED"
001700     END-IF
001800     STOP RUN.
