      *>--- conformance-case
      *> id: add-1985-composite-format-3-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-composite-format-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 9(10) VALUE 1.
          05 B PIC V9(9) VALUE 0.
       01 H.
          05 A PIC V9(8) VALUE 0.
          05 B PIC V9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING G TO H
           DISPLAY "DONE"
           STOP RUN.
