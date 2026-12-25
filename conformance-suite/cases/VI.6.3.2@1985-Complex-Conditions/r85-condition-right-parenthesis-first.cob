      *>--- conformance-case
      *> id: r85-condition-right-parenthesis-first
      *> rules: [1985-SR-VI.6.3.2.3-p3, 2002-SR-8.8.4.2.3-p2,
      *>    2014-SR-8.8.4.2.3-p2, SR-8.8.4.11.3-p2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-condition-right-parenthesis-first-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2.3: "There must be a one-to-one correspondence
      *> between left and right parentheses such that each left
      *> parenthesis is to the left of its corresponding right
      *> parenthesis."
      *> There is one of each, and the right one comes first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CRPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
<<         IF A = 1 ) AND ( B = 2 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
