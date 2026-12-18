      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-9
      *> rules: [2002-GR-12.2.7.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.3 GR9 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When REPOSITORY names interface-name-2, how do the
      *> specifier (name, AS literal) and the external repository select
      *> the interface: by name, by AS literal, or by the definition
      *> compiled in the same compilation group? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * INTERFACE I1 DECLARES ONE METHOD, GREET.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GREET.
       END INTERFACE I1.
      * CLASS C1 IMPLEMENTS I1; GREET RETURNS HELLO.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE IMPLEMENTS I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "HELLO" TO R.
       END METHOD GREET.
       END OBJECT.
       END CLASS C1.
      * MAIN PROGRAM NAMES I1 IN ITS REPOSITORY PARAGRAPH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       01 RES PIC X(5).
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING OBJ.
           INVOKE OBJ "GREET" RETURNING RES.
           DISPLAY RES.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP.
