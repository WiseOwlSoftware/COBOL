      *>--- conformance-case
      *> id: 2014-SR-11_7_2-5
      *> rules: [2002-SR-11.6.2-5, 2014-SR-11.7.2-5, SR-11.7.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_7_2-5-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR5 (§2014:11.7.2 SR5, §2002:11.6.2 SR5): "If
      *> property-name-1 is specified as a data-name in the
      *> working-storage section of the containing object definition,
      *> the PROPERTY clause shall not be specified in the data
      *> description entry of that data-name." The method is SET
      *> PROPERTY BAL, and BAL has the PROPERTY clause WITH NO SET,
      *> which makes no set property method. Fails if only two methods
      *> for the same access clash.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1172 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 BAL PIC 9(4) PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           MOVE V TO BAL.
       END METHOD.
       END OBJECT.
       END CLASS K1172.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1725M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1725M.
