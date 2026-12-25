      *>--- conformance-case
      *> id: pb532-picture-string-over-63-control
      *> rules: [2014-SR-13.18.40.2-4, SR-13.18.40.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb532-picture-string-over-63: the same program
      *> without the violation. The character-string has 63 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICL63C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC
<<     XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
