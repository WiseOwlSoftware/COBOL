      *>--- conformance-case
      *> id: l1c22-method-prototype-statement
      *> rules: [SR-14.2.2-11, 2014-SR-14.2.2-11,
      *>    2002-SR-14.1.2-11, GR-9.3.7-p1, GR-14.1-p3,
      *>    2014-SR-10.6.2-4, 2014-GR-9.3.7-p1, 2002-SR-10.5.2-5,
      *>    SR-10.6.2-4, 2002-GR-9.3.6-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A statement in a method prototype shows in the source text."}
      *> control: strong14-pd-object-format-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR11: "A procedure division in a method prototype
      *> shall contain only a procedure division header." (§2014:14.2.2
      *> and §2002:14.1.2 likewise.) The method prototype SAY holds a
      *> statement after its header. Fails if the marked line is
      *> accepted in silence.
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
       PROCEDURE DIVISION.
       END INTERFACE S14OOI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14OOJ.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
<<     PROCEDURE DIVISION. CONTINUE.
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
