      *>--- conformance-case
      *> id: class-for-alphanumeric-national-literal-control
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of class-for-alphanumeric-national-literal:
      *> the literal is alphanumeric, and only A belongs to the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSEXAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CZ FOR ALPHANUMERIC IS "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 Y PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CZ DISPLAY "X IN CZ" ELSE DISPLAY "X OUT" END-IF
           IF Y IS CZ DISPLAY "Y IN CZ" ELSE DISPLAY "Y OUT" END-IF
           STOP RUN.
