      *>--- conformance-case
      *> id: SR-14_9_14_3-4
      *> rules: [SR-14.9.14.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.3 SR4 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.14.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS EXCCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT EXCCLS.
       EXC-PARA.
           DISPLAY 'CAUGHT'
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL 'EXITSUB'
           DISPLAY 'NOT CAUGHT'
           STOP RUN.
       END PROGRAM EXITMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE EXCCLS.
       PROCEDURE DIVISION RAISING EXCCLS.
       SUB-PARA.
           INVOKE EXCCLS 'NEW' RETURNING WS-OBJ
           EXIT PROGRAM RAISING WS-OBJ.
       END PROGRAM EXITSUB.
