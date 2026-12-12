      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-RV-A_2_9_4-2
      *> rules: [1989-RV-A.2.9.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1989:A.2.9.4 RV2 (THE CHAR FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CH PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CHAR (66) TO WS-CH.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM CHARTST.
