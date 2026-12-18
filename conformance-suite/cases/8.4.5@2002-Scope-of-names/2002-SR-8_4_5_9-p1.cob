      *>--- conformance-case
      *> id: 2002-SR-8_4_5_9-p1
      *> rules: [2002-SR-8.4.5.9-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.9 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. STR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD GREET.
       END OBJECT.
       END CLASS STR.
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION.
       METHOD-ID. SET-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING P.
           SET ITEM TO P.
       END METHOD SET-IT.
       METHOD-ID. GET-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION RETURNING R.
           SET R TO ITEM.
       END METHOD GET-IT.
       END OBJECT.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS STR
           CLASS HOLDER
           CLASS STRHOLDER EXPANDS HOLDER USING STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE STRHOLDER.
       01 S1 USAGE OBJECT REFERENCE STR.
       01 S2 USAGE OBJECT REFERENCE STR.
       PROCEDURE DIVISION.
           INVOKE STRHOLDER "NEW" RETURNING H.
           INVOKE STR "NEW" RETURNING S1.
           INVOKE H "SET-IT" USING S1.
           INVOKE H "GET-IT" RETURNING S2.
           INVOKE S2 "GREET".
           IF S2 = S1
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF.
           STOP RUN.
       END PROGRAM MAINPROG.
