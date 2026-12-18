      *>--- conformance-case
      *> id: 2002-GR-14_1_3-13
      *> rules: [2002-GR-14.1.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR13 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: For a CALL between a COBOL runtime
      *> element and a non-COBOL one, which language products are
      *> supported, and what are the parameter matching, data
      *> representation, return value and omission rules? The 2002 text
      *> leaves all of these to the implementor. Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 5.
       01 WS-B PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           CALL "SUBPRG" USING BY REFERENCE WS-A BY CONTENT WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(3).
       01 LB PIC 9(3).
       PROCEDURE DIVISION USING LA LB.
           ADD LB TO LA
           MOVE 0 TO LB
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
