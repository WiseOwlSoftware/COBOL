      *>--- conformance-case
      *> id: GR-14_9_23_4-8
      *> rules: [GR-14.9.23.4-8, 2014-GR-14.9.22.3-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.4 GR8 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Calc.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Calc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Calc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 21.
       01 B PIC 9(4) VALUE 0.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE B TO B-E
           DISPLAY B-E
           INVOKE Calc "Twice" USING A RETURNING B
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
       END PROGRAM Main.
