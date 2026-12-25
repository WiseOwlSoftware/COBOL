      *>--- conformance-case
      *> id: GR-14_2_3-12
      *> rules: [GR-14.2.3-12, SR-8.10-p2, 2014-GR-14.2.3-12,
      *>    2014-GR-14.6.3-3, 2002-GR-14.1.3-12, 2002-GR-14.5.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.3 GR12 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:14.2.2
      *> SR7) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-SUBPX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USER-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-SUBPX.
       USER-PARA.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           CALL "SUBP"
           DISPLAY "AFTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION RAISING EC-USER-SUBPX.
           DISPLAY "IN SUBP"
           GOBACK RAISING EXCEPTION EC-USER-SUBPX.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
