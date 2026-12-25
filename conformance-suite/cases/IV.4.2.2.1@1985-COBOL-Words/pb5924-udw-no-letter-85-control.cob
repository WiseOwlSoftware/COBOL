      *>--- conformance-case
      *> id: pb5924-udw-no-letter-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-udw-no-letter-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWNOL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-2-3             PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
