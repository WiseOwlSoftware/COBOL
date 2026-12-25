      *>--- conformance-case
      *> id: divide-1985-composite-of-giving-items-ok
      *> rules: [1985-SR-VI.6.11.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of divide-1985-composite-of-giving-items: the
      *> same program with the violation removed. B and D have
      *> together 18 digits; 10 / 2 = 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVCMPG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(18) VALUE 0.
       01 C PIC V9 VALUE .5.
       01 D PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 2 INTO 10 GIVING B D.
           IF B = 5 DISPLAY "FIVE" END-IF.
           STOP RUN.
