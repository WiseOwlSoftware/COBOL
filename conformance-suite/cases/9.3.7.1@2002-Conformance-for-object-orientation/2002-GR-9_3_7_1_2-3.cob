      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-3
      *> rules: [2002-GR-9.3.7.1.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR3 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Paragraph is OBJECT. [IMPLEMENTS interface-name
      *> ...]; the test omits the period after OBJECT. It also DISPLAYs
      *> unedited numeric N, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * INTERFACE I2: TARGET INTERFACE (INTERFACE-2)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       01 N PIC 9(3) USAGE DISPLAY.
       PROCEDURE DIVISION USING P N.
       END METHOD SHOW.
       END INTERFACE I2.
      * INTERFACE I1: SAME PICTURE AND USAGE FOR EACH PARAMETER
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       01 N PIC 9(3) USAGE DISPLAY.
       PROCEDURE DIVISION USING P N.
       END METHOD SHOW.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       01 N PIC 9(3) USAGE DISPLAY.
       PROCEDURE DIVISION USING P N.
           DISPLAY P
           IF N = 42
               DISPLAY "N=042"
           ELSE
               DISPLAY "N BAD"
           END-IF.
       END METHOD SHOW.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I1
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE I1.
       01 O2 USAGE OBJECT REFERENCE I2.
       01 A PIC X(5) VALUE "HELLO".
       01 N PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
           INVOKE C "New" RETURNING O1
           SET O2 TO O1
           INVOKE O2 "SHOW" USING A N
           STOP RUN.
       END PROGRAM MAINP.
