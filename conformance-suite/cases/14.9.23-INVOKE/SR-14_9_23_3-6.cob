      *>--- conformance-case
      *> id: SR-14_9_23_3-6
      *> rules: [SR-14.9.23.3-6, 2014-SR-14.9.22.2-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR6 (INVOKE statement). An output test: the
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
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(3).
       PROCEDURE DIVISION USING N.
           ADD 1 TO N
           GOBACK.
       END METHOD Bump.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 NUM PIC 9(3) VALUE 41.
       01  NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING OBJ
           INVOKE OBJ "Bump" USING NUM
           MOVE NUM TO NUM-E
           DISPLAY NUM-E
           STOP RUN.
       END PROGRAM MainProg.
