      *>--- conformance-case
      *> id: FMT-8_4_3_4_2
      *> rules: [FMT-8.4.3.4.2, FMT-8.4.3.1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.4.2 (Inline method invocation). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. ADDTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A B RETURNING R.
           ADD A B GIVING R
           GOBACK.
       END METHOD ADDTWO.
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
       01 X PIC 9(4) VALUE 3.
       01 Y PIC 9(4) VALUE 4.
       01 Z PIC 9(4) VALUE 0.
       01  Z-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE CALC :: "ADDTWO" (X Y) TO Z
           MOVE Z TO Z-E
           DISPLAY Z-E
           STOP RUN.
       END PROGRAM MAINP.
