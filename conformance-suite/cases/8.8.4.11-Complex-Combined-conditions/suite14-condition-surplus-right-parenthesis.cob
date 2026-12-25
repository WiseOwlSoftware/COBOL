      *>--- conformance-case
      *> id: suite14-condition-surplus-right-parenthesis
      *> rules: [2002-SR-8.8.4.2.3-p2, 2014-SR-8.8.4.2.3-p2,
      *>    SR-8.8.4.11.3-p2, 1985-SR-VI.6.3.2.3-p3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: suite14_condition_parentheses_control
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.2.3 (§2002:8.8.4.2.3, §2023:8.8.4.11.3): "There
      *> shall be a one-to-one correspondence between left and right
      *> parentheses such that each left parenthesis is to the left of
      *> its corresponding right parenthesis." The last right
      *> parenthesis of the marked condition corresponds to no left
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEB3D880.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF (A = 1 OR B = 1) AND NOT B = 1) DISPLAY "TRUE" END-IF
           STOP RUN.
