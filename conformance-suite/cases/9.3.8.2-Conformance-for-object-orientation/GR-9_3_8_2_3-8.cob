      *>--- conformance-case
      *> id: GR-9_3_8_2_3-8
      *> rules: [GR-9.3.8.2.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.8.2.3 GR8 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:9.3.8.2.3
      *> GR8) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL P.
           IF P IS OMITTED
               DISPLAY "BASE OMITTED"
           ELSE
               DISPLAY "BASE " P
           END-IF
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. DERIVCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL Q.
           IF Q IS OMITTED
               DISPLAY "DERIVED OMITTED"
           ELSE
               DISPLAY "DERIVED " Q
           END-IF
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS DERIVCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTCONF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DERIVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           INVOKE DERIVCLS "SHOW" USING OMITTED
           INVOKE DERIVCLS "SHOW" USING ARG
           STOP RUN.
       END PROGRAM OPTCONF.
