      *>--- conformance-case
      *> id: pb1449-implements-without-property-accessor
      *> rules: [GR-11.7.4-6, 2014-GR-11.7-p1, 2002-SR-11.7.2-2,
      *>    2014-SR-11.8.2-2, SR-11.8.3-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The rule says
      *>    which method a prototype is, and the syntax rule on the
      *>    implementing object reads it"}
      *> control: pb1449-implements-without-property-accessor-control
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR2 (§2014:11.8.2 SR2, §2002:11.7.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces." The prototype is GET PROPERTY BAL.
      *> §2023:11.7.4 GR6: "If the GET phrase is specified, this method
      *> is a get property method for property-name-1." The object of
      *> PB1449N describes BAL without the PROPERTY clause and has no
      *> such method; in the control it has one. Fails if the
      *> prototypes of property methods are passed by.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1449J.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       END INTERFACE PB1449J.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1449N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1449J.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS PB1449J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       END OBJECT.
       END CLASS PB1449N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1449NM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1449NM.
