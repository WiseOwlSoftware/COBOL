      *>--- conformance-case
      *> id: reachable_object_is_not_destroyed
      *> rules: [GR-9.3.14.3-p2, 2002-GR-9.3.14.2-p2,
      *>    2014-GR-9.3.14.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.14.3 p2 (GR-9.3.14.3-p2): "An
      *> instance object is destroyed either when it is determined that
      *> the object cannot take part in the continued execution of the
      *> run unit, or when the run unit terminates, whichever occurs
      *> first."
      *> An object reachable only through another object is used after
      *> very many further creations; it must still hold 42 and 7.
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
