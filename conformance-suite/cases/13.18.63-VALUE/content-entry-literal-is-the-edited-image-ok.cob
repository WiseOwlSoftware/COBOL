      *>--- conformance-case
      *> id: content-entry-literal-is-the-edited-image-ok
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-numeric-literal-numeric-edited:
      *> literal-5 is the edited image of ten, an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1VC5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC ZZ9.99.
           88  VALUE " 10.00" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
