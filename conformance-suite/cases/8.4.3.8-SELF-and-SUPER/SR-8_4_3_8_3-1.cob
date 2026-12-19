      *>--- conformance-case
      *> id: SR-8_4_3_8_3-1
      *> rules: [SR-8.4.3.8.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.3 SR1 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Demo INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Show.
       PROCEDURE DIVISION.
           DISPLAY "SHOW"
           INVOKE SELF "Helper"
           GOBACK.
       END METHOD Show.
       IDENTIFICATION DIVISION.
       METHOD-ID. Helper.
       PROCEDURE DIVISION.
           DISPLAY "HELPER"
           GOBACK.
       END METHOD Helper.
       END OBJECT.
       END CLASS Demo.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Demo.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Demo.
       PROCEDURE DIVISION.
           INVOKE Demo "New" RETURNING obj
           INVOKE obj "Show"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MainProg.
