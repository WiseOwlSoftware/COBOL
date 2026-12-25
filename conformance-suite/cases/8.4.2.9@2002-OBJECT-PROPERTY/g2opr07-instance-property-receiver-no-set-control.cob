      *>--- conformance-case
      *> id: g2opr07-instance-property-receiver-no-set-control
      *> rules: [2002-SR-8.4.2.9.2-4, 2014-SR-8.4.2.9.2-4,
      *>    SR-8.4.3.9.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2opr07-instance-property-receiver-no-set:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR07-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2OPR07C
           PROPERTY PV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE G2OPR07C.
       01  W PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPR07C "NEW" RETURNING O.
           MOVE PV OF O TO W.
           MOVE 7 TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2OPR07-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPR07C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 9 VALUE 0 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS G2OPR07C.
