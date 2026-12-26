      *>--- conformance-case
      *> id: GR-12_3_8_4-10
      *> rules: [GR-12.3.8.4-10, 2014-SR-12.3.7.2-14,
      *>    2014-GR-12.3.7.3-10, 2002-GR-12.2.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2014-GR-11.10.3-1, GR-11.10.4-1,
      *>    2002-GR-11.9.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR10 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.4 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "MIDP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
           ADD 5 TO N
           GOBACK.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 10.
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL SUBP USING W
           MOVE W TO W-E
           DISPLAY W-E
           GOBACK.
       END PROGRAM MIDP.
