      *>--- conformance-case
      *> id: SR-11_6_3-5
      *> rules: [SR-11.6.3-5, DOC-A.4.10-2, 2014-SR-11.6.2-5,
      *>    2014-DOC-A.4.9-2]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR5 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.6.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I3 INHERITS FROM I1 I2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1
           INTERFACE I2.
       END INTERFACE I3.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I3.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS I3.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M INVOKED".
       END METHOD M.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I3.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING OBJ
           INVOKE OBJ "M"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
