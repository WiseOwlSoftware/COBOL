      *>--- conformance-case
      *> id: SR-14_9_23_3-21
      *> rules: [SR-14.9.23.3-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR21 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.23.3 SR21) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4) VALUE 0.
       01  Y-E PIC ZZZ9.
       01  X-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE Calc "Twice" USING BY VALUE X RETURNING Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. Calc INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Calc.
