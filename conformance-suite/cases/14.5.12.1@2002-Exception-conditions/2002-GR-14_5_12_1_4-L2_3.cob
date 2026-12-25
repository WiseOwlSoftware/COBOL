      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_3
      *> rules: [2002-GR-14.5.12.1.4-L2.3, 2014-GR-14.6.12.1.4-L2.3,
      *>    GR-14.6.13.1.5-L2.3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4, the same at §2014:14.6.12.1.4 and
      *> §2023:14.6.13.1.5: "Otherwise, if a PROPAGATE ON directive is
      *> in effect for the activating runtime element, the exception is
      *> propagated as if a GOBACK statement with the RAISING LAST
      *> EXCEPTION phrase were specified in this activating runtime
      *> element. However, if no applicable class or interface is
      *> specified in the RAISING phrase of the procedure division
      *> header in the activating element, the RAISING phrase is
      *> EXCEPTION EC-OO-EXCEPTION, instead of LAST EXCEPTION."
      *> MIDPROG and MIDPROG2 are the activating elements, under
      *> PROPAGATE ON and with no USE statement. The header of MIDPROG
      *> names FACTORY OF the class of the object that LOWPROG raises;
      *> the header of MIDPROG2 names an interface that the object of
      *> LOWPROG2 implements. The object itself reaches MAINPROG each
      *> time, whose procedures for the class and for the interface
      *> complete, and the statement after the CALL runs.
      *> MIDPROG3 is under PROPAGATE ON too, and has a USE statement
      *> for the class of the object: the rule before this one executes
      *> it, and "execution continues as specified in the activating
      *> statement for normal execution", so MIDDLE 3 CONTINUED follows
      *> and MAINPROG sees no object.
      *> Fails if the object is not propagated (MIDDLE CONTINUED), if
      *> EC-OO-EXCEPTION is propagated in its place, or if PROPAGATE ON
      *> comes before the USE statement of the activating element.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC
           INTERFACE MYIF.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OBJ-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       OBJ-PARA.
           DISPLAY "OBJECT PROPAGATED".
       IF-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYIF.
       IF-PARA.
           DISPLAY "OBJECT OF THE INTERFACE PROPAGATED".
       OO-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY "EC-OO-EXCEPTION"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           CALL "MIDPROG"
           DISPLAY "TOP CONTINUED"
           CALL "MIDPROG2"
           DISPLAY "TOP CONTINUED AGAIN"
           CALL "MIDPROG3"
           DISPLAY "TOP CONTINUED 3"
           STOP RUN.
       END PROGRAM MAINPROG.
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       PROCEDURE DIVISION RAISING FACTORY OF MYEXC.
       MID-PARA.
           CALL "LOWPROG"
           DISPLAY "MIDDLE CONTINUED"
           GOBACK.
       END PROGRAM MIDPROG.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE FACTORY OF MYEXC.
       PROCEDURE DIVISION RAISING FACTORY OF MYEXC.
       LOW-PARA.
           INVOKE MYEXC "GETSELF" RETURNING WS-REF
           GOBACK RAISING WS-REF.
       END PROGRAM LOWPROG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MYIF.
       END INTERFACE MYIF.
       CLASS-ID. MYEXC2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE MYIF.
       OBJECT.
       IMPLEMENTS MYIF.
       END OBJECT.
       END CLASS MYEXC2.
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       PROGRAM-ID. MIDPROG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MYIF.
       PROCEDURE DIVISION RAISING MYIF.
       MID-PARA.
           CALL "LOWPROG2"
           DISPLAY "MIDDLE CONTINUED"
           GOBACK.
       END PROGRAM MIDPROG2.
       PROGRAM-ID. MIDPROG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC2.
       PROCEDURE DIVISION RAISING MYEXC2.
       DECLARATIVES.
       OWN-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC2.
       OWN-PARA.
           DISPLAY "OWN PROCEDURE".
       END DECLARATIVES.
       MID-SECTION SECTION.
       MID-PARA.
           CALL "LOWPROG2"
           DISPLAY "MIDDLE 3 CONTINUED"
           GOBACK.
       END PROGRAM MIDPROG3.
       >>PROPAGATE OFF
       PROGRAM-ID. LOWPROG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE MYEXC2.
       PROCEDURE DIVISION RAISING MYEXC2.
       LOW-PARA.
           INVOKE MYEXC2 "NEW" RETURNING WS-REF
           GOBACK RAISING WS-REF.
       END PROGRAM LOWPROG2.
       CLASS-ID. MYEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF USAGE OBJECT REFERENCE FACTORY OF MYEXC.
       PROCEDURE DIVISION RETURNING LS-REF.
           SET LS-REF TO SELF
           GOBACK.
       END METHOD GETSELF.
       END FACTORY.
       END CLASS MYEXC.
