      *>--- conformance-case
      *> id: strong14-pd-object-format-legal
      *> rules: [SR-14.2.2-10, SR-14.2.2-11, SR-14.2.2-12,
      *>    SR-14.2.2-13, 2014-SR-14.2.2-10, 2014-SR-14.2.2-11,
      *>    2014-SR-14.2.2-12, 2014-SR-14.2.2-13,
      *>    2002-SR-14.1.2-10, 2002-SR-14.1.2-11,
      *>    2002-SR-14.1.2-12, 2002-SR-14.1.2-13, FMT-14.2.1,
      *>    2014-FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR10: "Formats 1 and 2 may be specified in a
      *> source element if and only if that source element is a
      *> function definition, a function prototype definition, a method
      *> definition, a program definition, or a program prototype
      *> definition." SR11: "A procedure division in a method prototype
      *> shall contain only a procedure division header." SR12: "Format
      *> 3 may be specified in a source element if and only if that
      *> source element is a factory definition, an instance
      *> definition, or an interface definition, but not in a method
      *> definition." SR13: "A procedure division in an interface
      *> definition, an instance definition, or a factory definition
      *> that is not in a method definition shall be an object-oriented
      *> format procedure division." (§2014:14.2.2 and §2002:14.1.2
      *> likewise.) A program, a function and a method hold statements;
      *> an interface, a factory and an instance definition hold a
      *> procedure division with no statement; a method prototype holds
      *> the header alone. The control of the flagged tests. Fails if
      *> any of these is refused.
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
