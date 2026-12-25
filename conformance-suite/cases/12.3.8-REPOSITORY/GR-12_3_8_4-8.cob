      *>--- conformance-case
      *> id: GR-12_3_8_4-8
      *> rules: [GR-12.3.8.4-8, SR-8.10-T1.27, 2014-GR-12.3.7.3-4,
      *>    2014-GR-12.3.7.3-8, 2014-SR-8.10-T1.20]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR8 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHolder USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. Describe.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       01 R PIC X(5).
       PROCEDURE DIVISION USING X RETURNING R.
       END METHOD Describe.
       END INTERFACE IHolder.

       IDENTIFICATION DIVISION.
       CLASS-ID. Thing INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GetName.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "THING" TO R.
       END METHOD GetName.
       END OBJECT.
       END CLASS Thing.

       IDENTIFICATION DIVISION.
       CLASS-ID. Holder INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Thing
           INTERFACE IHolder
           INTERFACE IHolderThing EXPANDS IHolder USING Thing.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IHolderThing.
       PROCEDURE DIVISION.
       METHOD-ID. Describe.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE Thing.
       01 R PIC X(5).
       PROCEDURE DIVISION USING X RETURNING R.
           INVOKE X "GetName" RETURNING R.
       END METHOD Describe.
       END OBJECT.
       END CLASS Holder.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Thing
           CLASS Holder
           INTERFACE IHolder
           INTERFACE IHolderThing EXPANDS IHolder USING Thing.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE IHolderThing.
       01 T USAGE OBJECT REFERENCE Thing.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE Thing "New" RETURNING T.
           INVOKE Holder "New" RETURNING H.
           INVOKE H "Describe" USING T RETURNING W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM MAINPROG.
