      *>--- conformance-case
      *> id: GR-14_6_13_1_3-7
      *> rules: [GR-14.6.13.1.3-7, 2014-GR-14.6.12.1.2-4,
      *>    GR-14.6.13.1.6-T13.139,
      *>    DOC-A.3-46, 2014-GR-14.6.12.1.5-T14.114]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.3 GR7 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.6.13.1.3 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           ADD 1 TO N
           DISPLAY "AFTER"
           STOP RUN.
