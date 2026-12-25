      *>--- conformance-case
      *> id: class-name-of-a-numeric-edited-item
      *> rules: [2002-SR-8.8.4.1.3.2-5, 2014-SR-8.8.4.1.3.2-4,
      *>    SR-8.8.4.4.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-name-of-a-numeric-edited-item-control
      *>---
      *> §2002:8.8.4.1.3.2 SR5: "ALPHABETIC, ALPHABETIC-LOWER,
      *> ALPHABETIC-UPPER, or class-name-1 shall not be specified if the
      *> category of the data item referenced by identifier-1 is
      *> boolean, numeric, or numeric-edited." E is numeric-edited, of
      *> usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSEDTH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO E
<<         IF E IS HEXD DISPLAY "T" END-IF
           STOP RUN.
