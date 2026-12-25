      *>--- conformance-case
      *> id: national-group-value-alphanumeric-literal-control
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of national-group-value-alphanumeric-literal: the
      *> literal is national, and it fills the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGVALB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE NATIONAL VALUE N"ABCD".
          05 X PIC N(2).
          05 Y PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF Y = N"CD"
               DISPLAY "Y IS CD"
           ELSE
               DISPLAY "Y IS WRONG"
           END-IF
           STOP RUN.
