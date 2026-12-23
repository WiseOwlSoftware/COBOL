      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-4-2
      *> rules: [2002-GR-12.2.6.3-4, 2014-GR-12.3.6.3-4,
      *>    2014-GR-12.3.6.3-2, 2014-GR-12.3.6.3-3,
      *>    2014-GR-8.3.1.1.1.5-p1, 2014-GR-12.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR4 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-33 IS SWM-C
               ON STATUS IS C-ON OFF STATUS IS C-OFF.
       PROCEDURE DIVISION.
           SET SWM-C TO ON
           CALL "SWSUB"
           IF C-OFF DISPLAY "MAIN SEES OFF" ELSE DISPLAY "MAIN SEES ON"
           END-IF
           STOP RUN.
       END PROGRAM SWMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-33 IS SWM-D
               ON STATUS IS D-ON OFF STATUS IS D-OFF.
       PROCEDURE DIVISION.
           IF D-ON DISPLAY "SUB SEES ON" ELSE DISPLAY "SUB SEES OFF"
           END-IF
           SET SWM-D TO OFF
           GOBACK.
       END PROGRAM SWSUB.
