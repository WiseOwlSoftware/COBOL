      *>--- conformance-case
      *> id: parameter-name-outside-its-class
      *> rules: [2002-SR-8.4.5.9-p1, 2014-SR-8.4.5.9-p1]
      *> requires: [A.4.10]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: parameter-name-outside-its-class-control
      *>---
      *> §2002:8.4.5.9 p1: "Parameter-names may be referenced only
      *> within the class definition or interface definition in which
      *> they are specified in the USING phrase". T is the
      *> parameter-name of the class HOLDER, and the marked entry stands
      *> in a program after it.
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
       PROGRAM-ID. PNOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS STR
           CLASS HOLDER
           CLASS STRHOLDER EXPANDS HOLDER USING STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE STRHOLDER.
<<     01 S1 USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PNOUT.
