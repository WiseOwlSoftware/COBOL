      *>--- conformance-case
      *> id: condition-name-literal-is-the-edited-image-ok
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7278-condition-name-numeric-literal-numeric-edited:
      *> literal-2 is the edited image of ten, an alphanumeric literal.
      *> SET ... TO TRUE places it in the conditional variable
      *> (§2023:14.9.39.4 GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7278OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC ZZ9.99.
           88  A-TEN VALUE " 10.00".
       PROCEDURE DIVISION.
       MAIN-P.
           SET A-TEN TO TRUE.
           DISPLAY "A=[" WS-A "]".
           STOP RUN.
