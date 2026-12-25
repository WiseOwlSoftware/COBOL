      *>--- conformance-case
      *> id: GR-14_8_2_3_3-1
      *> rules: [GR-14.8.2.3.3-1, GR-14.8.2.3.1-p1,
      *>    2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 GR1 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.5.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PET INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PET-NAME PIC X(3) VALUE "REX".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY PET-NAME.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OTHER USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING BY VALUE LS-OTHER.
           DISPLAY "GREET"
           INVOKE LS-OTHER "SPEAK".
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. TEST-IT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 WS-ME USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET WS-ME TO SELF
           INVOKE SELF "GREET" USING BY VALUE WS-ME.
       END METHOD TEST-IT.
       END OBJECT.
       END CLASS PET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE OBJECT REFERENCE PET.
       PROCEDURE DIVISION.
           INVOKE PET "NEW" RETURNING P
           INVOKE P "TEST-IT"
           STOP RUN.
       END PROGRAM MAINPROG.
