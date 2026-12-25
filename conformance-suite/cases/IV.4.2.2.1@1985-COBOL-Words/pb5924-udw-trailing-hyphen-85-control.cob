      *>--- conformance-case
      *> id: pb5924-udw-trailing-hyphen-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-udw-trailing-hyphen-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWHYP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM           PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
