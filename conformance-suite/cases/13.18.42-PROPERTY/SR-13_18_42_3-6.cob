      *>--- conformance-case
      *> id: SR-13_18_42_3-6
      *> rules: [SR-13.18.42.3-6, GR-9.3.2-p1, 2014-GR-9.3.2-p1,
      *>    2002-GR-9.3.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR6 (PROPERTY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Item INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Nm PIC X(5) PROPERTY VALUE "ALICE".
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Item.
       IDENTIFICATION DIVISION.
       CLASS-ID. Holder INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Item.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Inner USAGE OBJECT REFERENCE Item PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Holder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Holder
           CLASS Item
           PROPERTY Inner
           PROPERTY Nm.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  h USAGE OBJECT REFERENCE Holder.
       01  i USAGE OBJECT REFERENCE Item.
       01  j USAGE OBJECT REFERENCE Item.
       PROCEDURE DIVISION.
           INVOKE Holder "New" RETURNING h
           INVOKE Item "New" RETURNING i
           SET Inner OF h TO i
           SET j TO Inner OF h
           DISPLAY Nm OF j
           STOP RUN.
       END PROGRAM Main.
