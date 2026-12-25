      *>--- conformance-case
      *> id: c13n2-value-numeric-on-alphanumeric-ok
      *> rules: [1985-GR-VI.5.15.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      * The control of c13n2-value-numeric-on-alphanumeric: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2VNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
