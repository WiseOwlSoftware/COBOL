      *>--- conformance-case
      *> id: g2002-factory-lacks-interface-method-control
      *> rules: [SR-11.4.3-2, 2014-SR-11.4.2-2, 2002-SR-11.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-factory-lacks-interface-method:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09RBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C09WBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C09RBK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C09OBK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SPEAK.
       END INTERFACE L1C09OBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C09WBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C09OBK.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS L1C09OBK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "CONTROL".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS L1C09WBK.
