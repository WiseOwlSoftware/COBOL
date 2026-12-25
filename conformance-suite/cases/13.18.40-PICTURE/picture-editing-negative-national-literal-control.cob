      *>--- conformance-case
      *> id: picture-editing-negative-national-literal-control
      *> rules: [SR-13.18.40.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of picture-editing-negative-national-literal: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNEGNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC L99 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
