      *>--- conformance-case
      *> id: strong02_initialize_replacing_by_valid_senders
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> strong02-initialize-object-reference-by-superclass,
      *> strong02-initialize-program-pointer-by-pointer and
      *> strong02-initialize-alphanumeric-by-noninteger-item: each
      *> identifier-2 is one that SET or MOVE allows.
       CLASS-ID. S02IVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S02IVC.
       PROGRAM-ID. S02IVP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02IVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE S02IVC.
       01 O2 USAGE OBJECT REFERENCE S02IVC.
       01 P1 USAGE PROGRAM-POINTER.
       01 P2 USAGE PROGRAM-POINTER.
       01 A PIC X(4).
       01 S PIC 9(2) VALUE 15.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02IVC "NEW" RETURNING O2
           SET P2 TO ADDRESS OF PROGRAM "S02IVP"
           INITIALIZE O1 REPLACING OBJECT-REFERENCE DATA BY O2
           INITIALIZE P1 REPLACING PROGRAM-POINTER DATA BY P2
           INITIALIZE A REPLACING ALPHANUMERIC DATA BY S
           IF O1 = O2 DISPLAY "OBJECT" ELSE DISPLAY "NO OBJECT" END-IF
           IF P1 = P2 DISPLAY "PROGRAM" ELSE DISPLAY "NONE" END-IF
           DISPLAY "[" A "]"
           STOP RUN.
       END PROGRAM S02IVP.
