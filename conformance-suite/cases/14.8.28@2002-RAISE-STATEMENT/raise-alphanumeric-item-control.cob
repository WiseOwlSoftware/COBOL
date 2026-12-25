      *>--- conformance-case
      *> id: raise-alphanumeric-item-control
      *> rules: [2002-SR-14.8.28.2-2, 2014-SR-14.9.28.2-2,
      *>    SR-14.9.29.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> raise-alphanumeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSALN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "M".
           DISPLAY "DONE".
           STOP RUN.
