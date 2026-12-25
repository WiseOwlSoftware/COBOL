      *>--- conformance-case
      *> id: g2002-factory-lacks-interface-method
      *> rules: [SR-11.4.3-2, 2014-SR-11.4.2-2, 2002-SR-11.3.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-factory-lacks-interface-method-control
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR2 - "shall be such that the factory interface of
      *> this class conforms to all implemented interfaces": the
      *> interface has a method prototype SPEAK and the factory has no
      *> method of that name, so its interface does not conform. A
      *> method that does not agree with the prototype would break the
      *> METHOD-ID rule on an implemented method too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09RB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09WB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C09RB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09OB.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       END INTERFACE L1C09OB.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09WB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C09OB.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS L1C09OB.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS L1C09WB.
