      *>--- conformance-case
      *> id: g2imi04-inline-invocation-returning-any-length-control
      *> rules: [2002-SR-8.4.2.4.2-4, 2014-SR-8.4.2.4.2-4,
      *>    SR-8.4.3.4.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> g2imi04-inline-invocation-returning-any-length:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IMI04-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2IMI04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE G2IMI04C.
       01  W   PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2IMI04C "NEW" RETURNING OBJ.
           MOVE OBJ :: "GETV" TO W.
           DISPLAY "W=" W.
           STOP RUN.
       END PROGRAM G2IMI04-C.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2IMI04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AB" TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS G2IMI04C.
