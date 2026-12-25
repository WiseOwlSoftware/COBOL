      *>--- conformance-case
      *> id: zero-as-a-data-name-85-control
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of zero-as-a-data-name-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVZERO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
