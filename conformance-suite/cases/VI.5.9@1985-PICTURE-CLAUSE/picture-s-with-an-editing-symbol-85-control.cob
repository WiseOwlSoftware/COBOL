      *>--- conformance-case
      *> id: picture-s-with-an-editing-symbol-85-control
      *> rules: [1985-GR-VI.5.9.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of picture-s-with-an-editing-symbol-85: the same
      *> program with the symbol - in the place of S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -1.5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
