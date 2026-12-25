      *>--- conformance-case
      *> id: suite14_condition_parentheses_control
      *> rules: [2002-SR-8.8.4.2.3-p2, 2014-SR-8.8.4.2.3-p2,
      *>    SR-8.8.4.11.3-p2, 1985-SR-VI.6.3.2.3-p3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of suite14-condition-surplus-right-parenthesis.
      *> §2014:8.8.4.2.3 (§2002:8.8.4.2.3, §2023:8.8.4.11.3): each
      *> right parenthesis has its left parenthesis. A = 1 is true and
      *> B = 1 is false, so (A = 1 OR B = 1) AND NOT B = 1 is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDD8E212.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           IF (A = 1 OR B = 1) AND NOT (B = 1) DISPLAY "TRUE" END-IF
           STOP RUN.
