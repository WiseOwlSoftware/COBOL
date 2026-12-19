      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p5-legal
      *> rules: [2002-GR-8.6.2-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.2 p5 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-NUM   PIC 9(3) VALUE 10.
       01  SHARED-NUM-E PIC ZZ9.
       LOCAL-STORAGE SECTION.
       01  LS-ITEM      PIC X(4) VALUE "MAIN".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPROG" USING SHARED-NUM
           MOVE SHARED-NUM TO SHARED-NUM-E
           DISPLAY SHARED-NUM-E
           DISPLAY LS-ITEM
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LS-ITEM      PIC X(4) VALUE "SUB ".
       LINKAGE SECTION.
       01  L-NUM        PIC 9(3).
       PROCEDURE DIVISION USING L-NUM.
       SUB-PARA.
           ADD 5 TO L-NUM
           MOVE "SUBX" TO LS-ITEM
           DISPLAY LS-ITEM
           GOBACK.
       END PROGRAM SUBPROG.
