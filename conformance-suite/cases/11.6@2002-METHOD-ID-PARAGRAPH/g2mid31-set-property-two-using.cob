      *>--- conformance-case
      *> id: g2mid31-set-property-two-using
      *> rules: [2002-SR-11.6.2-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2mid31-set-property-two-using-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR7: a SET method has a single USING parameter;
      *> this one has two.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M31C INHERITS FROM BASE.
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
       01  LK-B PIC 9.
       PROCEDURE DIVISION USING LK-A LK-B.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS G2M31C.
