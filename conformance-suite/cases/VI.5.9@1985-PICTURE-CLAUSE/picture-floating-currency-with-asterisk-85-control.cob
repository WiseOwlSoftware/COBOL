      *>--- conformance-case
      *> id: picture-floating-currency-with-asterisk-85-control
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of picture-floating-currency-with-asterisk-85: one
      *> currency symbol is fixed insertion, which stands beside the
      *> suppression with asterisks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006FAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC $**9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
