      *>--- conformance-case
      *> id: SR-13_18_40_3-20
      *> rules: [SR-13.18.40.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR20 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.5 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICVDOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-NUM     PIC 9(3)V99 VALUE 123.45.
       01  B-EDIT    PIC 999.99.
       01  C-NUM     PIC 9V9 VALUE 0.5.
       01  D-EDIT    PIC 9.9.
       PROCEDURE DIVISION.
           MOVE A-NUM TO B-EDIT
           DISPLAY B-EDIT
           MOVE C-NUM TO D-EDIT
           DISPLAY D-EDIT
           STOP RUN.
