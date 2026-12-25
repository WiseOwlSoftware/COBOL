      *>--- conformance-case
      *> id: g2mid32-set-property-using-and-returning
      *> rules: [2002-SR-11.6.2-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2mid32-set-property-using-and-returning-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR7: a SET method has no RETURNING phrase; this one
      *> has one beside its USING parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M32C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. SET PROPERTY PV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       01  LK-R PIC 9.
       PROCEDURE DIVISION USING LK-A RETURNING LK-R.
           MOVE LK-A TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS G2M32C.
