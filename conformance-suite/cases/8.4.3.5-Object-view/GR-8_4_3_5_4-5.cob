      *>--- conformance-case
      *> id: GR-8_4_3_5_4-5
      *> rules: [GR-8.4.3.5.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.5.4 GR5 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.5.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetSelf.
       DATA DIVISION.
       LINKAGE SECTION.
       01 r USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING r.
           SET r TO SELF
           GOBACK.
       END METHOD GetSelf.
       IDENTIFICATION DIVISION.
       METHOD-ID. Hello.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY HELLO"
           GOBACK.
       END METHOD Hello.
       END FACTORY.
       END CLASS Greeter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 uref USAGE OBJECT REFERENCE.
       01 fref USAGE OBJECT REFERENCE FACTORY OF Greeter ONLY.
       PROCEDURE DIVISION.
           INVOKE Greeter "GetSelf" RETURNING uref
           SET fref TO uref AS FACTORY OF Greeter ONLY
           INVOKE fref "Hello"
           IF fref = uref
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM MAINPROG.
