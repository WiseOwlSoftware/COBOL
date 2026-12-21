      *>--- conformance-case
      *> id: SR-13_18_42_3-4
      *> rules: [SR-13.18.42.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.42.3 SR4 (PROPERTY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.42.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Sup INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Alpha PIC X(5) VALUE "AAAAA" PROPERTY.
       END OBJECT.
       END CLASS Sup.
       IDENTIFICATION DIVISION.
       CLASS-ID. Sub INHERITS Sup.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Sup.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Beta PIC X(5) VALUE "BBBBB" PROPERTY.
       END OBJECT.
       END CLASS Sub.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Mainprog.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Sub
           PROPERTY Alpha
           PROPERTY Beta.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Obj USAGE OBJECT REFERENCE Sub.
       PROCEDURE DIVISION.
           INVOKE Sub "New" RETURNING Obj
           DISPLAY Alpha OF Obj
           DISPLAY Beta OF Obj
           MOVE "XYZWV" TO Beta OF Obj
           DISPLAY Beta OF Obj
           DISPLAY Alpha OF Obj
           STOP RUN.
       END PROGRAM Mainprog.
