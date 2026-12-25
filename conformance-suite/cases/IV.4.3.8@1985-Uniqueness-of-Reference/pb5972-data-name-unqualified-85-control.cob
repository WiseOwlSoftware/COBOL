      *>--- conformance-case
      *> id: pb5972-data-name-unqualified-85-control
      *> rules: [1985-SR-IV.4.3.8.1-L2.1, 1985-SR-IV.4.2.2.1.1-L2.4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5972-data-name-unqualified-85: a qualifier
      *> makes the reference to the data item X unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5972C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F           PIC 9 VALUE 1.
               88  X       VALUE 1.
       01  R2.
           05  X           PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY X OF R2.
           STOP RUN.
