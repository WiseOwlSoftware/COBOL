      *>--- conformance-case
      *> id: 2002-GR-9_3_14_2-p2
      *> rules: [2002-GR-9.3.14.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.14.2 p2 (Object life cycle). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. R is PIC
      *> 9(3) and is DISPLAYed twice; 14.9.11.4 GR 1 leaves its device
      *> form to the implementor. Use a numeric-edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       PROCEDURE DIVISION USING V.
           MOVE V TO VAL.
       END METHOD SETVAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(3).
       PROCEDURE DIVISION RETURNING V.
           MOVE VAL TO V.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS HOLDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H1 USAGE OBJECT REFERENCE HOLDER.
       01 H2 USAGE OBJECT REFERENCE HOLDER.
       01 N PIC 9(3).
       01 R PIC 9(3).
       01 D-R PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE HOLDER "NEW" RETURNING H1
           MOVE 42 TO N
           INVOKE H1 "SETVAL" USING N
           INVOKE HOLDER "NEW" RETURNING H2
           MOVE 7 TO N
           INVOKE H2 "SETVAL" USING N
           SET H2 TO NULL
           MOVE 0 TO R
           INVOKE H1 "GETVAL" RETURNING R
           MOVE R TO D-R
           DISPLAY D-R
           SET H2 TO H1
           MOVE 0 TO R
           INVOKE H2 "GETVAL" RETURNING R
           MOVE R TO D-R
           DISPLAY D-R
           STOP RUN.
       END PROGRAM MAINP.
