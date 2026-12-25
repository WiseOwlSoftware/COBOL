      *>--- conformance-case
      *> id: relation-comp-item-as-the-object-85-control
      *> rules: [1985-SR-VI.6.3.1.1-p1, 1985-GR-VI.6.3.1.1.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of relation-comp-item-as-the-object-85: the numeric
      *> object has the usage DISPLAY too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCOBJC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC PIC 99 COMP VALUE 12.
       01  ND PIC 99 VALUE 12.
       01  AX PIC XX VALUE "12".
       PROCEDURE DIVISION.
       P1.
           IF AX = ND DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
