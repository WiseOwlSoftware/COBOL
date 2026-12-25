      *>--- conformance-case
      *> id: pb7805-property-of-an-elementary-item-control
      *> rules: [SR-8.4.3.9.3-2, 2002-SR-8.4.2.9.2-2,
      *>    2014-SR-8.4.2.9.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7805-property-of-an-elementary-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805N-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7805K
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  W PIC 9(4).
       01  O USAGE OBJECT REFERENCE PB7805K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7805K "NEW" RETURNING O
           MOVE BAL OF O TO W.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB7805N-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7805K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB7805K.
