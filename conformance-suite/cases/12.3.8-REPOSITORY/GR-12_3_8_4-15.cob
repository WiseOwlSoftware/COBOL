      *>--- conformance-case
      *> id: GR-12_3_8_4-15
      *> rules: [GR-12.3.8.4-15, SR-8.4.6.11-p1, 2014-GR-12.3.7.3-15,
      *>    2014-SR-8.4.5.10-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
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
       01  W-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PtCls "NEW" RETURNING Obj
           MOVE 42 TO PVal OF Obj
           MOVE PVal OF Obj TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE 7 TO PVal OF Obj
           MOVE PVal OF Obj TO W
           MOVE W TO W-E
           DISPLAY W-E
           GOBACK.
       END PROGRAM PropMain.
