      *>--- conformance-case
      *> id: FMT-8_4_3_8_2
      *> rules: [FMT-8.4.3.8.2, FMT-8.4.3.1.2, 2002-GR-8.4.2.8.3-2,
      *>    2014-GR-8.4.2.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.8.2 (SELF and SUPER). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.8.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "BASE GREET"
           INVOKE SELF "SHOWNAME"
           GOBACK.
       END METHOD GREET.
       METHOD-ID. SHOWNAME.
       PROCEDURE DIVISION.
           DISPLAY "BASE NAME"
           GOBACK.
       END METHOD SHOWNAME.
       END FACTORY.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD GREET"
           INVOKE SUPER "GREET"
           GOBACK.
       END METHOD GREET.
       METHOD-ID. SHOWNAME OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD NAME"
           GOBACK.
       END METHOD SHOWNAME.
       END FACTORY.
       END CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILDCLS.
       PROCEDURE DIVISION.
           INVOKE CHILDCLS "GREET"
           STOP RUN.
       END PROGRAM SELFSUP.
