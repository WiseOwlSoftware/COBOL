      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-activation
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-PROGRAM-NOT-FOUND  ADDRESS OF PROGRAM gives NULL.
      *> EC-PROGRAM-ARG-OMITTED  the parameter reads as spaces; a store
      *>     into it is kept during the activation.
      *> A GOBACK RAISING whose activator has checking off returns, and
      *>     execution goes on after the CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "NOSUCHPG".
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM NM
           IF PP = NULL DISPLAY "ADDRESS NULL".
           CALL "D14A163CS" AS NESTED USING OMITTED
           CALL "D14A163CR"
           DISPLAY "AFTER RAISING"
           CALL "D14A163CT"
           DISPLAY "AFTER RAISING LAST"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163CS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "WWWW".
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B REDEFINES A PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL A.
           MOVE A TO W
           DISPLAY "OMITTED [" W "]"
           MOVE "ABCD" TO A
           DISPLAY "OMITTED STORE [" A "]"
           GOBACK.
       END PROGRAM D14A163CS.
       END PROGRAM D14A163C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163CR.
       PROCEDURE DIVISION.
           GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
       END PROGRAM D14A163CR.
       >>TURN EC-USER-U1 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163CT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-U1.
       D-P.
           DISPLAY "HANDLER"
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S SECTION.
       S-P.
           RAISE EXCEPTION EC-USER-U1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM D14A163CT.
