      *>--- conformance-case
      *> id: picture-of-simple-insertion-symbols-only-85-control
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of picture-of-simple-insertion-symbols-only-85: one
      *> symbol 9 follows the three symbols B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006PBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC B(3)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
