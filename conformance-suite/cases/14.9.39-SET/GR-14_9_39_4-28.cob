      *>--- conformance-case
      *> id: GR-14_9_39_4-28
      *> rules: [GR-14.9.39.4-28, GR-14.6.13.1.1-p3,
      *>    2014-FMT-14.9.35.1, 2014-GR-14.9.35.3-28, FMT-14.9.39.2,
      *>    GR-14.9.39.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR28 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.39.4 GR28) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: With a SIZE ERROR phrase specified, 14.7.5
      *> sets no EC-SIZE exception (that list applies only without the
      *> phrase), so 'STATUS SET' is not derivable. Raise a nonfatal
      *> user exception with checking on instead (RAISE GR1, 14.6.13.1.4
      *> rule 4). (§2023:14.9.39.4 GR28)
       >>TURN EC-USER-ONE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SMALL PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           RAISE EXCEPTION EC-USER-ONE
           IF FUNCTION EXCEPTION-STATUS NOT = SPACES
               DISPLAY "STATUS SET"
           ELSE
               DISPLAY "STATUS NOT SET"
           END-IF
           SET LAST EXCEPTION TO OFF
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "STATUS CLEARED"
           ELSE
               DISPLAY "STATUS NOT CLEARED"
           END-IF
           IF EXCEPTION-OBJECT = NULL
               DISPLAY "OBJECT NULL"
           ELSE
               DISPLAY "OBJECT NOT NULL"
           END-IF
           STOP RUN.
