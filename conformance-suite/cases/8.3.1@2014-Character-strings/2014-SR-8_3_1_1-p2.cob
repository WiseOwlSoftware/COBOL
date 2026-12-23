      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-p2
      *> rules: [2014-SR-8.3.1.1-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1 p2 (Character-strings). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A compilation-variable-name that is also a system-name
      *> (C01), a context-sensitive word (CYCLE), an intrinsic
      *> function name (ABS), and a paragraph-name (PARA-A).
       >>DEFINE C01 AS 1
       >>DEFINE CYCLE AS 2
       >>DEFINE ABS AS 3
       >>DEFINE PARA-A AS 4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVINT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-OF-PAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE -7.
       01 E PIC ZZZ9.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM PARA-A
       >>IF C01 = 1
           DISPLAY "SYSTEM-NAME VAR"
       >>END-IF
       >>IF CYCLE = 2
           DISPLAY "CONTEXT VAR"
       >>END-IF
       >>IF ABS = 3
           DISPLAY "FUNCTION VAR"
       >>END-IF
       >>IF PARA-A = 4
           DISPLAY "PARAGRAPH VAR"
       >>END-IF
           PERFORM UNTIL I = 2
              ADD 1 TO I
              EXIT PERFORM CYCLE
           END-PERFORM
           COMPUTE E = FUNCTION ABS(N)
           DISPLAY E
           STOP RUN.
       PARA-A.
           DISPLAY "PARA-A".
