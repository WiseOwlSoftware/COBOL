      *>--- conformance-case
      *> id: 2002-SR-8_4_2_8_2-2
      *> rules: [2002-SR-8.4.2.8.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.8.2 SR2 (SELF and SUPER). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR2:
      *> 'This identifier format shall not be specified as a receiving
      *> operand.' SELF used only as sending/invoking object; but the
      *> program DISPLAYs unedited numeric CNT; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DEMO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W-REF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE SELF "GREET"
           SET W-REF TO SELF
           INVOKE W-REF "GREET"
           GOBACK.
       END METHOD HELLO.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 CNT-E PIC Z.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "GREET " CNT-E
           GOBACK.
       END METHOD GREET.
       END OBJECT.
       END CLASS DEMO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE DEMO.
       PROCEDURE DIVISION.
           INVOKE DEMO "New" RETURNING OBJ
           INVOKE OBJ "HELLO"
           STOP RUN.
       END PROGRAM MAINPGM.
