      *>--- conformance-case
      *> id: parameter-name-outside-its-class-control
      *> rules: [2002-SR-8.4.5.9-p1, 2014-SR-8.4.5.9-p1]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of parameter-name-outside-its-class: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. STR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS STR.
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE T.
       END OBJECT.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNOUT-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS STR
           CLASS HOLDER
           CLASS STRHOLDER EXPANDS HOLDER USING STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE STRHOLDER.
       01 S1 USAGE OBJECT REFERENCE STR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PNOUT-C.
