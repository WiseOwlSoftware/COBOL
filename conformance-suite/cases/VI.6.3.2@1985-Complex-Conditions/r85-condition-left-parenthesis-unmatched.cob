      *>--- conformance-case
      *> id: r85-condition-left-parenthesis-unmatched
      *> rules: [1985-SR-VI.6.3.2.3-p3, 2002-SR-8.8.4.2.3-p2,
      *>    2014-SR-8.8.4.2.3-p2, SR-8.8.4.11.3-p2, 1985-SR-IV.4.2.1-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-condition-left-parenthesis-unmatched-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2.3: "There must be a one-to-one correspondence
      *> between left and right parentheses such that each left
      *> parenthesis is to the left of its corresponding right
      *> parenthesis."
      *> The first left parenthesis has no right one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CLPU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF ((A = 1) AND (B = 2) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
