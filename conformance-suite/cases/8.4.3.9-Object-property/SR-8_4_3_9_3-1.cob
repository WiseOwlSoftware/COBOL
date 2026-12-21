      *>--- conformance-case
      *> id: SR-8_4_3_9_3-1
      *> rules: [SR-8.4.3.9.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.9.3 SR1 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Ctr INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Amount PIC 9(3) VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Ctr.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PropProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Ctr
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Obj USAGE OBJECT REFERENCE Ctr.
       01 Work PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE Ctr "New" RETURNING Obj
           MOVE 42 TO Amount OF Obj
           DISPLAY Amount OF Obj
           MOVE Amount OF Obj TO Work
           ADD 1 TO Work
           MOVE Work TO Amount OF Obj
           DISPLAY Amount OF Obj
           STOP RUN.
       END PROGRAM PropProg.
