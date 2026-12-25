      *>--- conformance-case
      *> id: SR-12_3_8_3-16
      *> rules: [SR-12.3.8.3-16, FMT-12.3.8.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR16 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Total PIC 9(4) VALUE 0 PROPERTY.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PropDemo.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Total.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Obj USAGE OBJECT REFERENCE Counter.
       01 W PIC 9(4).
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING Obj
           MOVE Total OF Obj TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE 42 TO Total OF Obj
           MOVE Total OF Obj TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM PropDemo.
