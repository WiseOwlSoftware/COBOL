      *>--- conformance-case
      *> id: g2mid30-get-property-no-returning
      *> rules: [2002-SR-11.6.2-6]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2mid30-get-property-no-returning-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR6: a GET method has a single RETURNING phrase;
      *> this one has none.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M30C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
<<     METHOD-ID. GET PROPERTY PV.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS G2M30C.
