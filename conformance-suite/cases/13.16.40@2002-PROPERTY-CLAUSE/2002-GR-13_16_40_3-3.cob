      *>--- conformance-case
      *> id: 2002-GR-13_16_40_3-3
      *> rules: [2002-GR-13.16.40.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.40.3 GR3 (PROPERTY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. DISPLAY W
      *> shows PIC 9(4), whose device form is the implementor's
      *> (14.9.11.4 GR1). FINAL changes no output; the form's acceptance
      *> is the witness; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) PROPERTY IS FINAL.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PARENT.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILD INHERITS FROM PARENT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENT.
       END CLASS CHILD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILD
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CHILD.
       01 W PIC Z(3)9.
       PROCEDURE DIVISION.
           INVOKE CHILD "NEW" RETURNING OBJ
           MOVE 1234 TO BAL OF OBJ
           MOVE BAL OF OBJ TO W
           DISPLAY W
           MOVE 42 TO BAL OF OBJ
           MOVE BAL OF OBJ TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
