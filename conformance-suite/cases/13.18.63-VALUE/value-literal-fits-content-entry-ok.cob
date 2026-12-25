      *>--- conformance-case
      *> id: value-literal-fits-content-entry-ok
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3, SR-13.18.63.3-5,
      *>    2014-SR-13.18.63.2-5, 2002-SR-13.16.61.2-5,
      *>    SR-13.18.63.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of value-signed-literal-unsigned-content-entry,
      *> value-alphanumeric-literal-national-content-entry and
      *> value-national-literal-edited-content-entry: each literal fits
      *> its item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U1 PIC S9.
           88  VALUE +5 VALID.
       01  U2 PIC N(3).
           88  VALUE N"ABC" VALID.
       01  U3 PIC ZZ9 USAGE DISPLAY.
           88  VALUE "  1" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
