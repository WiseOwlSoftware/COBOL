      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-8
      *> rules: [2002-GR-9.3.7.1.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR8 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P1.
           IF P1 IS OMITTED
               DISPLAY "PARENT OMITTED"
           ELSE
               DISPLAY "PARENT " P1
           END-IF
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PARENTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDC INHERITS FROM PARENTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P1.
           IF P1 IS OMITTED
               DISPLAY "CHILD OMITTED"
           ELSE
               DISPLAY "CHILD " P1
           END-IF
           EXIT METHOD.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CHILDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC
           CLASS CHILDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PARENTC.
       01 WS-ARG PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           INVOKE CHILDC "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING OMITTED
           INVOKE OBJ "SHOW" USING WS-ARG
           STOP RUN.
       END PROGRAM MAINP.
