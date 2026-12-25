      *>--- conformance-case
      *> id: value_national_for_national_edited
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of value-alphanumeric-for-national-edited-flagged: the
      *> literal is national. It is placed as it is, without editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VNEDN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC NN/NN VALUE N"AB/CD".
       PROCEDURE DIVISION.
       MAIN-P.
           IF E = N"AB/CD" DISPLAY "OK" END-IF
           STOP RUN.
