      *>--- conformance-case
      *> id: g2opr05-factory-property-receiver-no-set-control
      *> rules: [2002-SR-8.4.2.9.2-4, 2014-SR-8.4.2.9.2-4,
      *>    SR-8.4.3.9.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2opr05-factory-property-receiver-no-set:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR05-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR05C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR05C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE PV OF G2OPR05C TO W.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM G2OPR05-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR05C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS G2OPR05C.
