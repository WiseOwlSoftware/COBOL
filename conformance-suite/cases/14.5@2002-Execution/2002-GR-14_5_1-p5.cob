      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p5
      *> rules: [2002-GR-14.5.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.1 p5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How does this implementor define calling a non-COBOL module
      *> from a COBOL run unit (naming, linkage, parameter passing,
      *> return), so a program could observe it? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-N
           DISPLAY "N=" WS-N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(2).
       PROCEDURE DIVISION USING LN.
           ADD 10 TO LN
           DISPLAY "IN SUBPROG"
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
