      *>--- conformance-case
      *> id: GR-8_4_3_9_4-3
      *> rules: [GR-8.4.3.9.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.9.4 GR3 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PropCls INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 raw-val PIC 9V99 VALUE 1.25.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY amt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 r PIC 9V9.
       PROCEDURE DIVISION RETURNING r.
           MOVE raw-val TO r
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY amt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 v PIC 9V9.
       PROCEDURE DIVISION USING BY VALUE v.
           MOVE v TO raw-val
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. Raw.
       DATA DIVISION.
       LINKAGE SECTION.
       01 r2 PIC 9V99.
       PROCEDURE DIVISION RETURNING r2.
           MOVE raw-val TO r2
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
           PROPERTY amt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE PropCls.
       01 w PIC 9V99.
       01 ed1 PIC 9.9.
       01 ed2 PIC 9.99.
       PROCEDURE DIVISION.
           INVOKE PropCls "New" RETURNING obj
           MOVE amt OF obj TO ed1
           DISPLAY ed1
           ADD 0.05 TO amt OF obj
           INVOKE obj "Raw" RETURNING w
           MOVE w TO ed2
           DISPLAY ed2
           STOP RUN.
       END PROGRAM PropTest.
