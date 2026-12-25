      *>--- conformance-case
      *> id: relation-numeric-with-a-group-85-control
      *> rules: [1985-SR-VI.6.3.1.1.2-3, 1985-GR-VI.6.3.1.1.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of relation-noninteger-with-a-group-85 and of
      *> relation-comp-item-with-a-group-85: the subject I is an integer
      *> and has the usage DISPLAY, as the item of the group G has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  NC PIC 99 COMP VALUE 15.
       01  I PIC 99 VALUE 15.
       01  G.
           05  G1 PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
           IF I = G DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
