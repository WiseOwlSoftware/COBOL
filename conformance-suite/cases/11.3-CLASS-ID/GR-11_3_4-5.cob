      *>--- conformance-case
      *> id: GR-11_3_4-5
      *> rules: [GR-11.3.4-5, GR-9.3.12-p1, GR-11.3.1-p1, SR-8.10-T1.27]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.4 GR5 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.3.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ELEM.
       END CLASS ELEM.

       IDENTIFICATION DIVISION.
       CLASS-ID. BOX USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION.
           SET R TO NULL
           IF R = NULL
              DISPLAY "T REF IS NULL"
           END-IF
           DISPLAY "BOX HELLO"
           GOBACK.
       END METHOD HELLO.
       END FACTORY.
       END CLASS BOX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM
           CLASS BOX
           CLASS ELEMBOX EXPANDS BOX USING ELEM.
       PROCEDURE DIVISION.
           INVOKE ELEMBOX "HELLO"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
