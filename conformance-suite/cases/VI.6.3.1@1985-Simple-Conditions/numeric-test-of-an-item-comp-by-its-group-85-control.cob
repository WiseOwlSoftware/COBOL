      *>--- conformance-case
      *> id: numeric-test-of-an-item-comp-by-its-group-85-control
      *> rules: [1985-SR-VI.6.3.1.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of numeric-test-of-an-item-comp-by-its-group-85:
      *> the group has no USAGE clause, so the usage of CP is DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NTCGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  CP PIC 999.
       PROCEDURE DIVISION.
       P1.
           MOVE 123 TO CP.
           IF CP IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
