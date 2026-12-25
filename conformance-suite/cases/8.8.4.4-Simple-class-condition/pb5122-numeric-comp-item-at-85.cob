      *>--- conformance-case
      *> id: pb5122-numeric-comp-item-at-85
      *> rules: [1985-SR-VI.6.3.1.2-p3, SR-8.8.4.4.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5122-numeric-comp-item-at-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "Identifier-1 must reference a data item
      *> whose usage is explicitly or implicitly DISPLAY. If
      *> identifier-1 is a function-identifier, it must reference an
      *> alphanumeric function."
      *> The usage of CP is COMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5122NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CP PIC 999 COMP VALUE 123.
       01  DP PIC 999 VALUE 123.
       PROCEDURE DIVISION.
       P1.
<<         IF CP IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
