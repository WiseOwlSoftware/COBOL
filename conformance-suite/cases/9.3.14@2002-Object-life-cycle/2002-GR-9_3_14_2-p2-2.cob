      *>--- conformance-case
      *> id: 2002-GR-9_3_14_2-p2-2
      *> rules: [2002-GR-9.3.14.2-p2, 2014-GR-9.3.14.2-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.14.2 p2: an object that can take part in the
      *> continued execution of the run unit is not destroyed. The
      *> first object is reachable only through another object;
      *> 200000 unreferenced objects are created, and then the chain
      *> is followed: its state is intact.
       IDENTIFICATION DIVISION.
       CLASS-ID. LCNODE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9(3) VALUE 0.
       01 NXT USAGE OBJECT REFERENCE LCNODE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETUP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       01 N USAGE OBJECT REFERENCE LCNODE.
       PROCEDURE DIVISION USING V N.
           MOVE V TO VAL
           SET NXT TO N.
       END METHOD SETUP.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETNXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N USAGE OBJECT REFERENCE LCNODE.
       PROCEDURE DIVISION RETURNING N.
           SET N TO NXT.
       END METHOD GETNXT.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       PROCEDURE DIVISION RETURNING V.
           MOVE VAL TO V.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS LCNODE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LCNODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HEAD USAGE OBJECT REFERENCE LCNODE.
       01 TAIL USAGE OBJECT REFERENCE LCNODE.
       01 TMP USAGE OBJECT REFERENCE LCNODE.
       01 NOBJ USAGE OBJECT REFERENCE LCNODE.
       01 N PIC 9(3).
       01 I PIC 9(6).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           SET NOBJ TO NULL
           INVOKE LCNODE "NEW" RETURNING TAIL
           MOVE 42 TO N
           INVOKE TAIL "SETUP" USING N NOBJ
           INVOKE LCNODE "NEW" RETURNING HEAD
           MOVE 7 TO N
           INVOKE HEAD "SETUP" USING N TAIL
           SET TAIL TO NULL
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 200000
               INVOKE LCNODE "NEW" RETURNING TMP
               MOVE 999 TO N
               INVOKE TMP "SETUP" USING N NOBJ
           END-PERFORM
           SET TMP TO NULL
           INVOKE HEAD "GETNXT" RETURNING TAIL
           IF TAIL = NULL
               DISPLAY "LOST"
           ELSE
               INVOKE TAIL "GETVAL" RETURNING N
               MOVE N TO E
               DISPLAY E
           END-IF
           INVOKE HEAD "GETVAL" RETURNING N
           MOVE N TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM LCMAIN.
