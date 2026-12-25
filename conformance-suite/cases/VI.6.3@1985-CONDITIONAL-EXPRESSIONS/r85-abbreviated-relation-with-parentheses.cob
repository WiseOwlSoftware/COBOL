      *>--- conformance-case
      *> id: r85-abbreviated-relation-with-parentheses
      *> rules: [1985-SR-VI.6.3.3-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-abbreviated-relation-with-parentheses-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.3: a relation condition may be abbreviated when
      *> it has a common subject "and no parentheses are used within
      *> such a consecutive sequence".
      *> The second and the third relation are abbreviated and stand in
      *> parentheses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ABPA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 2.
       01  C PIC 9 VALUE 7.
       01  D PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
<<         IF A > B AND (< C OR D) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
