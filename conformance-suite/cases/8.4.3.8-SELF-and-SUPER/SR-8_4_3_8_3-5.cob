      *>--- conformance-case
      *> id: SR-8_4_3_8_3-5
      *> rules: [SR-8.4.3.8.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.3 SR5 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.8.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLOA.
       PROCEDURE DIVISION.
           DISPLAY "A".
       END METHOD HELLOA.
       END FACTORY.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLOB.
       PROCEDURE DIVISION.
           DISPLAY "B".
       END METHOD HELLOB.
       END FACTORY.
       END CLASS BCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CCLS INHERITS FROM ACLS BCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS
           CLASS BCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLOA OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C".
       END METHOD HELLOA.
       IDENTIFICATION DIVISION.
       METHOD-ID. GOMETH.
       PROCEDURE DIVISION.
           INVOKE ACLS OF SUPER "HELLOA"
           INVOKE BCLS OF SUPER "HELLOB"
           INVOKE SELF "HELLOA".
       END METHOD GOMETH.
       END FACTORY.
       END CLASS CCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CCLS.
       PROCEDURE DIVISION.
           INVOKE CCLS "GOMETH"
           GOBACK.
       END PROGRAM MAINPGM.
