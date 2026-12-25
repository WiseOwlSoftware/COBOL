      *>--- conformance-case
      *> id: l1c22-format3-in-program
      *> rules: [SR-14.2.2-12, 2014-SR-14.2.2-12, 2002-SR-14.1.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-object-format-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR12: "Format 3 may be specified in a source
      *> element if and only if that source element is a factory
      *> definition, an instance definition, or an interface
      *> definition, but not in a method definition." (§2014:14.2.2 and
      *> §2002:14.1.2 likewise.) A program definition holds a method
      *> definition, which only the object-oriented format writes.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OOM.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT-ORIENTED FORMAT"
           GOBACK.
       END PROGRAM S14OOM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OOP.
       PROCEDURE DIVISION.
<<     METHOD-ID. IN1. PROCEDURE DIVISION. END METHOD IN1.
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
       PROCEDURE DIVISION.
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
