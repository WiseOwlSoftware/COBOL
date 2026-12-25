      *>--- conformance-case
      *> id: r85-picture-final-period-not-last-clause-control
      *> rules: [1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-final-period-not-last-clause: the
      *> USAGE clause stands before the PICTURE clause, whose final
      *> period the separator period follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85FPERC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W USAGE DISPLAY PIC 99..
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
