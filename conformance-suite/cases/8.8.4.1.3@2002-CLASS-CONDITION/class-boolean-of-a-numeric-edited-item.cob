      *>--- conformance-case
      *> id: class-boolean-of-a-numeric-edited-item
      *> rules: [2002-SR-8.8.4.1.3.2-4, 2014-SR-8.8.4.1.3.2-5,
      *>    SR-8.8.4.4.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-boolean-of-a-numeric-edited-item-control
      *>---
      *> §2002:8.8.4.1.3.2 SR4: "BOOLEAN shall not be specified if the
      *> category of the data item referenced by identifier-1 is numeric
      *> or numeric-edited." E is numeric-edited, of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSEDTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO E
<<         IF E IS BOOLEAN DISPLAY "T" END-IF
           STOP RUN.
