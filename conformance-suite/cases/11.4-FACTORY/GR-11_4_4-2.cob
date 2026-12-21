      *>--- conformance-case
      *> id: GR-11_4_4-2
      *> rules: [GR-11.4.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.4.4 GR2 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.4.4 GR2c) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GREET.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       FACTORY.
           IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "C1FAC" TO R.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETME.
       END FACTORY.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2 INHERITS C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "C2FAC" TO R.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETME2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETME2.
       END FACTORY.
       END CLASS C2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           CLASS C2
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REF USAGE OBJECT REFERENCE I1.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE C1 "GETME" RETURNING REF
           INVOKE REF "GREET" RETURNING W
           DISPLAY W
           INVOKE C2 "GETME2" RETURNING REF
           INVOKE REF "GREET" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
