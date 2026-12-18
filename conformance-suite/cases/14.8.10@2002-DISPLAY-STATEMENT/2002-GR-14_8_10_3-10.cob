      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-10
      *> rules: [2002-GR-14.8.10.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR10 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: For the standard display device of a run, is vertical
      *> positioning applicable, and how would ignoring it differ
      *> observably in DISPLAYed output from applying it? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPVPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(5) VALUE "LINE2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LINE1"
           DISPLAY WS-TEXT WITH NO ADVANCING
           STOP RUN.
