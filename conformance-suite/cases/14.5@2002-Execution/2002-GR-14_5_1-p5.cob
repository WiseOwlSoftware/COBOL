      *>--- conformance-case
      *> id: 2002-GR-14_5_1-p5
      *> rules: [2002-GR-14.5.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.1 p5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: the
      *> requirements for the relationship and interaction between the
      *> COBOL and the non-COBOL modules are defined by the implementor;
      *> what the text leaves to the implementor, which this test does
      *> not show: 14.5.1 p5: a run unit may contain non-COBOL modules,
      *> but how they relate to and interact with COBOL modules is
      *> 'defined by the implementor'. No portable program can show it.
      *> The test also DISPLAYs unedited numeric WS-N; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 5.
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-N
           MOVE WS-N TO WS-E
           DISPLAY "N=" WS-E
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
