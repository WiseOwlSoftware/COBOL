      *>--- conformance-case
      *> id: l1c22-interface-pd-not-format3
      *> rules: [SR-14.2.2-13, SR-14.2.2-10, 2014-SR-14.2.2-13,
      *>    2014-SR-14.2.2-10, 2002-SR-14.1.2-13,
      *>    2002-SR-14.1.2-10, GR-14.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A statement outside a method definition shows in the source text."}
      *> control: strong14-pd-object-format-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR13: "A procedure division in an interface
      *> definition, an instance definition, or a factory definition
      *> that is not in a method definition shall be an object-oriented
      *> format procedure division." (§2014:14.2.2 and §2002:14.1.2
      *> likewise.) The interface definition's own procedure division
      *> holds a statement (SR10 states the same restriction from the
      *> other side). Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OOM.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT-ORIENTED FORMAT"
           GOBACK.
       END PROGRAM S14OOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OOP.
       PROCEDURE DIVISION.
           CONTINUE.
       END PROGRAM S14OOP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14OOF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           CONTINUE.
       END FUNCTION S14OOF.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14OOI.
<<     PROCEDURE DIVISION. CONTINUE.
       END INTERFACE S14OOI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14OOJ.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
       END METHOD SAY.
       END INTERFACE S14OOJ.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OOC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S14OOC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14OOD.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OM.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD OM.
       END OBJECT.
       END CLASS S14OOD.
