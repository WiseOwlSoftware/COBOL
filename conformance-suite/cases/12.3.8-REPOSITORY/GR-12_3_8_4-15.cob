      *>--- conformance-case
      *> id: GR-12_3_8_4-15
      *> rules: [GR-12.3.8.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.4 GR15 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PtCls INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PVal PIC 9(3) PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PtCls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PropMain.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PtCls
           PROPERTY PVal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Obj USAGE OBJECT REFERENCE PtCls.
       01 W PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE PtCls "NEW" RETURNING Obj
           MOVE 42 TO PVal OF Obj
           MOVE PVal OF Obj TO W
           DISPLAY W
           MOVE 7 TO PVal OF Obj
           MOVE PVal OF Obj TO W
           DISPLAY W
           GOBACK.
       END PROGRAM PropMain.
