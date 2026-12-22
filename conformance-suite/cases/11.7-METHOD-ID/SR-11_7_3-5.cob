      *>--- conformance-case
      *> id: SR-11_7_3-5
      *> rules: [SR-11.7.3-5, 2014-SR-11.7.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR5 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.7.3 SR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Acct INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Bal PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY Bal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OUT-VAL PIC 9(4).
       PROCEDURE DIVISION RETURNING OUT-VAL.
           COMPUTE OUT-VAL = Bal + 1000
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY Bal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 IN-VAL PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE IN-VAL.
           COMPUTE Bal = IN-VAL * 2
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Acct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acct
           PROPERTY Bal.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-REF USAGE OBJECT REFERENCE Acct.
       01 W PIC 9(4).
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE Acct "NEW" RETURNING A-REF
           MOVE 21 TO Bal OF A-REF
           MOVE Bal OF A-REF TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINP.
