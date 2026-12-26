      *>--- conformance-case
      *> id: exit_goback_raising_object_of_indirect_subclass
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.17.2-4,
      *>    SR-14.9.14.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 a) (§2002:14.8.13.2 SR5 a); for GOBACK
      *> §2014:14.9.17.2 SR4 a)): the class of identifier-1 "or one of
      *> the superclasses of that class is specified in the RAISING
      *> phrase of the procedure division header".
      *> M1310C inherits from M1310B, and M1310B from M1310A. The
      *> objects are of the class M1310C, the headers name M1310A, two
      *> steps above it. Each statement raises the object in the main
      *> program, whose declarative for M1310A gets it, and execution
      *> goes on after the CALL.
      *> Fails if a compiler looks only at the class itself and at the
      *> classes of its own INHERITS clause.
       IDENTIFICATION DIVISION.
       CLASS-ID. M1310A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS M1310A.
       IDENTIFICATION DIVISION.
       CLASS-ID. M1310B INHERITS FROM M1310A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M1310A.
       END CLASS M1310B.
       IDENTIFICATION DIVISION.
       CLASS-ID. M1310C INHERITS FROM M1310B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M1310B.
       END CLASS M1310C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310RM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M1310A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SECT SECTION.
           USE AFTER EXCEPTION OBJECT M1310A.
       D-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           CALL "M1310RX".
           DISPLAY "AFTER EXIT PROGRAM".
           CALL "M1310RG".
           DISPLAY "AFTER GOBACK".
           STOP RUN.
       END PROGRAM M1310RM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310RX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M1310A
           CLASS M1310C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE M1310C.
       PROCEDURE DIVISION RAISING M1310A.
       SUB-P.
           INVOKE M1310C "NEW" RETURNING O.
           EXIT PROGRAM RAISING O.
       END PROGRAM M1310RX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310RG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M1310A
           CLASS M1310C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE M1310C.
       PROCEDURE DIVISION RAISING M1310A.
       SUB-P.
           INVOKE M1310C "NEW" RETURNING O.
           GOBACK RAISING O.
       END PROGRAM M1310RG.
