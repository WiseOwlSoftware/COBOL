      *>--- conformance-case
      *> id: alphanumeric-property-computed
      *> rules: [2002-SR-8.4.2.9.2-6, 2014-SR-8.4.2.9.2-6,
      *>    SR-8.4.3.9.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: alphanumeric-property-computed-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR6 (§2002:8.4.2.9.2 SR6, §2014:8.4.2.9.2
      *> SR6): "This object property may be specified wherever a data
      *> item with that description would be valid as a receiving
      *> item."
      *> The set property method of NM takes an item PIC X(3). The
      *> receiving item of COMPUTE shall be numeric or numeric-edited
      *> (§2023:14.9.8.3 SR1), so the marked line is refused. The
      *> control stores into NM by MOVE. Fails if the receiving item of
      *> COMPUTE is not checked when it is a property and the number is
      *> converted to characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRRCVM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRRCVC
           PROPERTY NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRRCVC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PRRCVC "NEW" RETURNING O
<<         COMPUTE NM OF O = 1 + 1
           DISPLAY "STORED"
           STOP RUN.
       END PROGRAM PRRCVM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRRCVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY NM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC X(3).
       PROCEDURE DIVISION USING LK-V.
           DISPLAY "SET " LK-V.
       END METHOD.
       END OBJECT.
       END CLASS PRRCVC.
