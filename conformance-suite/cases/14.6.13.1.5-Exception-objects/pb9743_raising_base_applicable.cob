*>--- conformance-case
*> id: pb9743_raising_base_applicable
*> rules: [GR-14.6.13.1.5-L2.1, GR-14.6.13.1.5-L2.2]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> kb/Work PB9743.  ISO/IEC 1989:2023 §2023:14.6.13.1.5: an EXIT
      *> or GOBACK with RAISING LAST EXCEPTION propagates the exception
      *> object when it is "an object whose class is specified or whose
      *> class is a subclass of a class specified in the RAISING phrase
      *> of the procedure division header"; when no applicable class or
      *> interface is specified there, EXCEPTION EC-OO-EXCEPTION is
      *> raised instead.  §2023:16.1 provides the class BASE, whose two
      *> halves are types of the runtime and of no compiled module.
      *> 1. RAISING BASE: PB9743ERR is a subclass of BASE, so the object
      *>    arrives and the caller's object declarative runs.
      *> 2. RAISING FACTORY OF BASE: the reference has no FACTORY phrase
      *>    ("the presence or absence of the FACTORY phrase is the
      *>    same"), so the condition arrives.
      *> A test against another type gives each leg the other line.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9743ERR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB9743ERR.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9743M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9743ERR.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OBJECT-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PB9743ERR.
       OBJECT-P.
           DISPLAY "OBJECT".
           RESUME AT NEXT STATEMENT.
       CONDITION-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       CONDITION-P.
           DISPLAY "EC-OO-EXCEPTION".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB9743A".
           DISPLAY "AFTER-1".
           CALL "PB9743B".
           DISPLAY "AFTER-2".
           STOP RUN.
       END PROGRAM PB9743M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9743A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB9743ERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE PB9743ERR.
       PROCEDURE DIVISION RAISING BASE.
       DECLARATIVES.
       OBJECT-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PB9743ERR.
       OBJECT-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB9743ERR "NEW" RETURNING E.
           RAISE E.
           DISPLAY "NOT REACHED 1".
           GOBACK.
       END PROGRAM PB9743A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9743B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB9743ERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE PB9743ERR.
       PROCEDURE DIVISION RAISING FACTORY OF BASE.
       DECLARATIVES.
       OBJECT-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PB9743ERR.
       OBJECT-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB9743ERR "NEW" RETURNING E.
           RAISE E.
           DISPLAY "NOT REACHED 2".
           GOBACK.
       END PROGRAM PB9743B.
