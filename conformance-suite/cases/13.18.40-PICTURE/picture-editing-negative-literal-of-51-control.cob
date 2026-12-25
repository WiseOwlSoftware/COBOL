      *>--- conformance-case
      *> id: picture-editing-negative-literal-of-51-control
      *> rules: [SR-13.18.40.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-negative-literal-of-51: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNEG51C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC L99 EDITING L FOR NEGATIVE
           "--------------------------------------------------".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
