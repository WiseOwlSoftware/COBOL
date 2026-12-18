      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_1-p1
      *> rules: [2002-GR-9.3.7.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.1 p1 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(9).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "INHERITED" TO LS-OUT.
       END METHOD GREET.
       END FACTORY.
       END CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDCLS INHERITS FROM PARENTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OWNM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(3).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "OWN" TO LS-OUT.
       END METHOD OWNM.
       END FACTORY.
       END CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILDCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(9).
       01 WS-B PIC X(3).
       PROCEDURE DIVISION.
           INVOKE CHILDCLS "OWNM" RETURNING WS-B.
           DISPLAY WS-B.
           INVOKE CHILDCLS "GREET" RETURNING WS-A.
           DISPLAY WS-A.
           STOP RUN.
       END PROGRAM MAINPROG.
