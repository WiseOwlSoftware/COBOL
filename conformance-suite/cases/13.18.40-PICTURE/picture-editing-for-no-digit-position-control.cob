      *>--- conformance-case
      *> id: picture-editing-for-no-digit-position-control
      *> rules: [SR-13.18.40.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-for-no-digit-position: a 9
      *> before the L, one digit position. The item is negative, so L
      *> shows the hyphen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORNDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
