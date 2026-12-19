      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-4
      *> rules: [2002-GR-14.8.13.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR4 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: "If the activating runtime element is a
      *> non-COBOL element, execution continues in the activating
      *> element in an implementor-defined fashion."; what the text
      *> leaves to the implementor, which this test does not show: GR4
      *> "execution continues in the activating element in an
      *> implementor-defined fashion" leaves open what happens after
      *> EXIT when a non-COBOL element activated the program. A
      *> COBOL-only program cannot reach this case; the test's COBOL
      *> caller is governed by GR6 (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.1-45); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
