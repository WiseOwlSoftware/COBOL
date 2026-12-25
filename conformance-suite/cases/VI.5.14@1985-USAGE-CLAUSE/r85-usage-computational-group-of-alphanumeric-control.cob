      *>--- conformance-case
      *> id: r85-usage-computational-group-of-alphanumeric-control
      *> rules: [1985-SR-VI.5.14.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-usage-computational-group-of-alphanumeric:
      *> the item X is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85UGAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE IS COMPUTATIONAL.
           05  X PIC 9.
           05  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO N.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
