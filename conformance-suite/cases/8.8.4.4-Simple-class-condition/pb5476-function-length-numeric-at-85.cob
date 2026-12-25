      *>--- conformance-case
      *> id: pb5476-function-length-numeric-at-85
      *> rules: [1985-SR-VI.6.3.1.2-p3, SR-8.8.4.4.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5476-function-length-numeric-at-85-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "Identifier-1 must reference a data item
      *> whose usage is explicitly or implicitly DISPLAY. If
      *> identifier-1 is a function-identifier, it must reference an
      *> alphanumeric function."
      *> LENGTH is an integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5476N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X5 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P1.
<<         IF FUNCTION LENGTH (X5) IS NUMERIC
               DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
