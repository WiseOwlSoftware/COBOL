      *>--- conformance-case
      *> id: item-with-a-value-and-no-picture-85-control
      *> rules: [1985-SR-VI.5.3.3-3, 1985-SR-VI.5.9.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of item-with-a-value-and-no-picture-85: the item
      *> has a PICTURE clause for the three characters of the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X.
           STOP RUN.
