      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-4
      *> rules: [2002-GR-14.8.13.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR4 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When a non-COBOL element activates a COBOL program
      *> that executes EXIT PROGRAM, how does execution continue in the
      *> activator? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'BEFORE CALL'
           CALL 'SUBPG' USING WS-FLAG
           DISPLAY 'AFTER CALL ' WS-FLAG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-FLAG PIC X.
       PROCEDURE DIVISION USING LS-FLAG.
       SUB-PARA.
           MOVE 'Y' TO LS-FLAG
           DISPLAY 'IN SUB'
           EXIT PROGRAM.
           DISPLAY 'NOT REACHED'.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
