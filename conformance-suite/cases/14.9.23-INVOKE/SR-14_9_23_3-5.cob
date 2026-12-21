      *>--- conformance-case
      *> id: SR-14_9_23_3-5
      *> rules: [SR-14.9.23.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR5 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ADDUP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF PIC 9(4).
       01 LS-VAL PIC 9(4).
       01 LS-RES PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE LS-REF
                                BY VALUE LS-VAL
                          RETURNING LS-RES.
           COMPUTE LS-RES = LS-REF + LS-VAL
           MOVE 9 TO LS-REF
           MOVE 7 TO LS-VAL
           GOBACK.
       END METHOD ADDUP.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 10.
       01 B PIC 9(4) VALUE 5.
       01 R PIC 9(4) VALUE 0.
       01  R-E PIC ZZZ9.
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE CALC "ADDUP" USING BY CONTENT A BY VALUE B
               RETURNING R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           INVOKE CALC "ADDUP" USING BY REFERENCE A BY VALUE B
               RETURNING R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
       END PROGRAM MAINP.
