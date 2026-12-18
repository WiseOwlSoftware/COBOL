      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p1
      *> rules: [2002-GR-9.2.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.4 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does §9.2.4 p1 require any observable behavior from a program,
      *> such as where the cursor is placed or what effect the
      *> SPECIAL-NAMES CURSOR clause has without an ACCEPT screen, or is
      *> it only descriptive? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURSPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CURSOR-LINE PIC 99.
          05 CURSOR-COL  PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO CURSOR-LINE
           MOVE 12 TO CURSOR-COL
           DISPLAY "CURSOR " CURSOR-LINE "," CURSOR-COL
           STOP RUN.
