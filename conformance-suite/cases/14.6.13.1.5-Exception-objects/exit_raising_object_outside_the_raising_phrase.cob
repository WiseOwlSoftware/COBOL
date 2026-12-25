      *>--- conformance-case
      *> id: exit_raising_object_outside_the_raising_phrase
      *> rules: [GR-14.6.13.1.5-L2.1, 2014-GR-14.6.12.1.4-L2.1,
      *>    2002-GR-14.5.12.1.4-L2.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.5 (§2014:14.6.12.1.4 and §2002:14.5.12.1.4
      *> likewise): when the object raised by an EXIT statement is
      *> neither "an object whose class is specified or whose class is
      *> a subclass of a class specified in the RAISING phrase of the
      *> procedure division header" nor "an object that implements an
      *> interface specified in the RAISING phrase", "execution of the
      *> EXIT or GOBACK statement is as if EXCEPTION EC-OO-EXCEPTION
      *> were specified in the RAISING phrase". EXROA implements the
      *> interface EXROI, and EXROB does not. EXRO1: RAISING EXROI, an
      *> object of EXROA: the object is propagated. EXRO2: RAISING
      *> EXROA, an object of EXROB. EXRO3: RAISING EXROI, an object of
      *> EXROB. A compiler in which EXIT always propagates the object,
      *> or in which an interface lets every object pass, displays
      *> OBJECT for EXRO2 or for EXRO3.
      *> EXRO4: RAISING EXROA, without the FACTORY phrase, and the
      *> factory object of EXROA, raised through an object reference
      *> described with it. a) asks that "the presence or absence of
      *> the FACTORY phrase is the same" in both, so it is as if
      *> EC-OO-EXCEPTION were raised. A compiler that compares only
      *> the class displays OBJECT OF EXROA after AFTER 3.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXROI.
       END INTERFACE EXROI.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXROA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE EXROI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS EXROI.
       END OBJECT.
       END CLASS EXROA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXROB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXROB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXROM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXROA
           CLASS EXROB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXROA.
       D1-P.
           DISPLAY "OBJECT OF EXROA"
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION OBJECT EXROB.
       D2-P.
           DISPLAY "OBJECT OF EXROB"
           RESUME AT NEXT STATEMENT.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       D3-P.
           DISPLAY "EC-OO-EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "EXRO1"
           DISPLAY "AFTER 1"
           CALL "EXRO2"
           DISPLAY "AFTER 2"
           CALL "EXRO3"
           DISPLAY "AFTER 3"
           CALL "EXRO4"
           DISPLAY "AFTER 4"
           STOP RUN.
       END PROGRAM EXROM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRO1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXROA
           CLASS EXROB
           INTERFACE EXROI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE EXROA.
       PROCEDURE DIVISION RAISING EXROI.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXROA.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           INVOKE EXROA "NEW" RETURNING X
           RAISE X
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM EXRO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRO2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXROA
           CLASS EXROB
           INTERFACE EXROI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE EXROB.
       PROCEDURE DIVISION RAISING EXROA.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXROB.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           INVOKE EXROB "NEW" RETURNING X
           RAISE X
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM EXRO2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRO3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXROA
           CLASS EXROB
           INTERFACE EXROI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE EXROB.
       PROCEDURE DIVISION RAISING EXROI.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXROB.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           INVOKE EXROB "NEW" RETURNING X
           RAISE X
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM EXRO3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRO4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXROA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE OBJECT REFERENCE FACTORY OF EXROA.
       PROCEDURE DIVISION RAISING EXROA.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION OBJECT EXROA.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           SET X TO EXROA
           RAISE X
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM EXRO4.
