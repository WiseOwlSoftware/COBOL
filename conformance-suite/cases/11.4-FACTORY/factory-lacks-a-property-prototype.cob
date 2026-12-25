      *>--- conformance-case
      *> id: factory-lacks-a-property-prototype
      *> rules: [2002-SR-11.3.2-2, 2014-SR-11.4.2-2, SR-11.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-lacks-a-property-prototype-control
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR2 (§2014:11.4.2 SR2, §2002:11.3.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the factory interface of this class conforms to all
      *> implemented interfaces." The prototype is GET PROPERTY BAL. The
      *> factory describes BAL without the PROPERTY clause and has no
      *> such method. Fails if the prototypes of property methods are
      *> passed by, or looked for in the object only.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLPPJ.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD.
       END INTERFACE FLPPJ.
       IDENTIFICATION DIVISION.
       CLASS-ID. FLPPN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE FLPPJ.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS FLPPJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       END FACTORY.
       END CLASS FLPPN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLPPNM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FLPPNM.
