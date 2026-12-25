      *>--- conformance-case
      *> id: g2opr04-factory-property-sender-no-get-control
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2opr04-factory-property-sender-no-get:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR04-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR04C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR04C.
       01  W PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO PV OF G2OPR04C.
           MOVE 5 TO W.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM G2OPR04-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS G2OPR04C.
