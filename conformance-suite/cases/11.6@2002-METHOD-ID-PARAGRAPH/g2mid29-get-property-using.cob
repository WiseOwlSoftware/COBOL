      *>--- conformance-case
      *> id: g2mid29-get-property-using
      *> rules: [2002-SR-11.6.2-6]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2mid29-get-property-using-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR6: a GET method has no USING parameter; this one
      *> has one.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M29C INHERITS FROM BASE.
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
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       01  LK-R PIC 9.
       PROCEDURE DIVISION USING LK-A RETURNING LK-R.
           MOVE W-V TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS G2M29C.
