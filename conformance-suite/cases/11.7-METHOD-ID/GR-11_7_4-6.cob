      *>--- conformance-case
      *> id: GR-11_7_4-6
      *> rules: [GR-11.7.4-6, GR-11.7.1-p1, 2014-GR-11.7.3-6,
      *>    FMT-11.7.2, 2014-GR-11.7-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.4 GR6 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.7.4 GR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PropCls INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Amount.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-AMT PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-AMT.
           MOVE 42 TO LS-AMT
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PropCls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PropTest.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PropCls
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PropCls.
       01 WS-AMT PIC 9(3).
       01  WS-AMT-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PropCls "NEW" RETURNING OBJ
           MOVE Amount OF OBJ TO WS-AMT
           MOVE WS-AMT TO WS-AMT-E
           DISPLAY WS-AMT-E
           STOP RUN.
       END PROGRAM PropTest.
