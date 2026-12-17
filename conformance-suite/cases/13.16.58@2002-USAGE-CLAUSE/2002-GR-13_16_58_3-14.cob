      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-14
      *> rules: [2002-GR-13.16.58.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR14 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           EXIT METHOD.
       END METHOD GETME.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO"
           EXIT METHOD.
       END METHOD HELLO.
       END FACTORY.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE ACLS "GETME" RETURNING U
           INVOKE U "HELLO"
           STOP RUN.
       END PROGRAM OREF.
