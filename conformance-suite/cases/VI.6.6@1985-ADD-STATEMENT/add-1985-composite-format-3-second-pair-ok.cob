      *>--- conformance-case
      *> id: add-1985-composite-format-3-second-pair-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-composite-format-3-second-pair: the
      *> same program with the violation removed. The second pair has
      *> 18 digits. B of H is .25 + .5 = .75.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP3S-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B PIC V9(9) VALUE .5.
          05 A PIC 9(10) VALUE 1.
       01 H.
          05 B PIC V9(9) VALUE .25.
          05 A PIC V9(8) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING G TO H
           IF B OF H = .75 DISPLAY "FIRST PAIR ADDED" END-IF
           STOP RUN.
