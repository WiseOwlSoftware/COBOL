      *>--- conformance-case
      *> id: GR-8_4_3_9_4-1
      *> rules: [GR-8.4.3.9.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.9.4 GR1 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Acct INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 bal PIC 9(3) VALUE 41.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Balance.
       DATA DIVISION.
       LINKAGE SECTION.
       01 r PIC 9(3).
       PROCEDURE DIVISION RETURNING r.
           COMPUTE r = bal + 1
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Acct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acct
           PROPERTY Balance.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 o USAGE OBJECT REFERENCE Acct.
       01 x PIC X(5).
       PROCEDURE DIVISION.
           INVOKE Acct "New" RETURNING o
           MOVE Balance OF o TO x
           DISPLAY "[" x "]"
           STOP RUN.
       END PROGRAM Main.
