      *>--- conformance-case
      *> id: 2014-SR-8_4_2_4_2-2
      *> rules: [2014-SR-8.4.2.4.2-2, 2002-SR-8.4.2.4.2-2,
      *>    SR-8.4.3.4.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_4_2_4_2-2-control
      *>---
      *> §2014:8.4.2.4.2 SR2 (Inline method invocation). A refusal: the
      *> rule forbids line 16 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2138 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9ILZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9ILZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S9ILZC.
       01 N PIC X(8) VALUE "ABC".
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE S9ILZC "NEW" RETURNING O.
<<         MOVE NULL :: "NAME" TO W.
           STOP RUN.
       END PROGRAM S9ILZ.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9ILZC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC X(8).
       PROCEDURE DIVISION RETURNING LK.
           MOVE "OBJECT" TO LK.
       END METHOD NAME.
       END OBJECT.
       END CLASS S9ILZC.
