      *>--- conformance-case
      *> id: SR-12_3_8_3-4
      *> rules: [SR-12.3.8.3-4, 2002-SR-12.2.7.2-4, 2014-SR-12.3.7.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR4 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PAYLOAD INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PAYLOAD.
       IDENTIFICATION DIVISION.
       CLASS-ID. HOLDER INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HELD-ITEM USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "HOLDER EXPANDED"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PAYHOLDER EXPANDS HOLDER USING PAYLOAD
           CLASS HOLDER
           CLASS PAYLOAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PAYHOLDER.
       PROCEDURE DIVISION.
           INVOKE PAYHOLDER "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
