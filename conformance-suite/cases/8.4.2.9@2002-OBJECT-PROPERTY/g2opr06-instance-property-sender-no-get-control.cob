      *>--- conformance-case
      *> id: g2opr06-instance-property-sender-no-get-control
      *> rules: [2002-SR-8.4.2.9.2-3, 2014-SR-8.4.2.9.2-3,
      *>    SR-8.4.3.9.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2opr06-instance-property-sender-no-get:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR06-C.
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
           MOVE 5 TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR06-C.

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
