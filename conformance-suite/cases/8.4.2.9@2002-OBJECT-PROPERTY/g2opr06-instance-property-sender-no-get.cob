      *>--- conformance-case
      *> id: g2opr06-instance-property-sender-no-get
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3, GR-13.18.42.4-1, 2002-GR-13.16.40.3-1,
      *>    2014-GR-13.18.42.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule of the
      *>    object property asks for the method that the general rule says
      *>    is not generated"}
      *> control: g2opr06-instance-property-sender-no-get-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.9.2 SR3 - "If the object property is used as a
      *> sending item, a get property method shall exist for
      *> property-name-1 in the object referenced by identifier-1 or in
      *> the factory object of the class class-name-1." This case takes
      *> the identifier-1 (instance object) arm: PV is described
      *> PROPERTY WITH NO GET, so no get property method exists
      *> (§2002:13.16.40.3), and PV OF ... is written as a sending item.
      *> The receiving use of the same property just before it is legal
      *> (its set method exists) and the class is otherwise valid, so
      *> the only ground for refusal is SR3; the refusal is expected on
      *> the line that uses PV as a sending item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR06C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR06C.
       01  W PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPR06C "NEW" RETURNING O.
           MOVE 7 TO PV OF O.
<<         MOVE PV OF O TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR06.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR06C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPR06C.
