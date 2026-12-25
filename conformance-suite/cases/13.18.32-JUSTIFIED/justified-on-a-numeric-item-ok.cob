      *>--- conformance-case
      *> id: justified-on-a-numeric-item-ok
      *> rules: [2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3,
      *>    SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of justified-on-a-numeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTNUM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
