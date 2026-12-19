      *>--- conformance-case
      *> id: GR-14_8_3_3-L2_2
      *> rules: [GR-14.8.3.3-L2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 GRL2.2 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.8.3.3 GRL2.2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3).99.
       PROCEDURE DIVISION.
           CALL "SUBP" RETURNING X
           DISPLAY X
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3)V99 VALUE 12.5.
       LINKAGE SECTION.
       01 R PIC 9(3).99.
       PROCEDURE DIVISION RETURNING R.
           MOVE N TO R
           GOBACK.
       END PROGRAM SUBP.
