      *>--- conformance-case
      *> id: GR-12_3_8_4-3
      *> rules: [GR-12.3.8.4-3, GR-9.3.12-p1, GR-9.3.12-p2,
      *>    2014-GR-12.3.7.3-3, 2014-GR-9.3.12-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR3 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.8.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ELEM-CLASS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET-NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-NAME PIC X(4).
       PROCEDURE DIVISION RETURNING LS-NAME.
           MOVE "ELEM" TO LS-NAME
           GOBACK.
       END METHOD GET-NAME.
       END FACTORY.
       END CLASS ELEM-CLASS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BOX INHERITS FROM BASE USING PARM-CLASS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PARM-CLASS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 WS-NAME PIC X(4).
       PROCEDURE DIVISION.
           INVOKE PARM-CLASS "GET-NAME" RETURNING WS-NAME
           DISPLAY "BOX:" WS-NAME
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS BOX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN-PROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BOX
           CLASS ELEM-CLASS
           CLASS MY-BOX EXPANDS BOX USING ELEM-CLASS.
       PROCEDURE DIVISION.
           INVOKE MY-BOX "SHOW"
           STOP RUN.
       END PROGRAM MAIN-PROG.
