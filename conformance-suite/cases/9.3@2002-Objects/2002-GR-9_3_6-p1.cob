      *>--- conformance-case
      *> id: 2002-GR-9_3_6-p1
      *> rules: [2002-GR-9.3.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.6 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: never DISPLAY an unedited numeric item. Lines 30 and 51
      *> DISPLAY LS-IN and WS-OUT (PIC 9(2)), whose device form
      *> 14.9.11.4 GR1 leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-IN  PIC 9(2).
       01 LS-OUT PIC 9(2).
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
       END METHOD GREET.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC Z9.
       LINKAGE SECTION.
       01 LS-IN  PIC 9(2).
       01 LS-OUT PIC 9(2).
       PROCEDURE DIVISION USING LS-IN RETURNING LS-OUT.
           MOVE LS-IN TO WS-ED
           DISPLAY "IN METHOD" WS-ED
           COMPUTE LS-OUT = LS-IN * 2
           GOBACK.
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           INTERFACE IGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE IGREET.
       01 WS-IN  PIC 9(2) VALUE 7.
       01 WS-OUT PIC 9(2) VALUE 0.
       01 WS-ED  PIC Z9.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING WS-OBJ
           INVOKE WS-OBJ "GREET" USING WS-IN RETURNING WS-OUT
           MOVE WS-OUT TO WS-ED
           DISPLAY "RESULT " WS-ED
           STOP RUN.
       END PROGRAM MAINPROG.
