      *>--- conformance-case
      *> id: GR-9_3_8_2_3-1
      *> rules: [GR-9.3.8.2.3-1, 2014-GR-9.3.8.1.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR1 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ADDER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ADDTO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE A BY REFERENCE B.
       END METHOD ADDTO.
       END INTERFACE ADDER.
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ADDER.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS ADDER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ADDTO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE A BY REFERENCE B.
           ADD A TO B
           MOVE 0 TO A
           GOBACK.
       END METHOD ADDTO.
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
       01 V PIC 9(4) VALUE 5.
       01 W PIC 9(4) VALUE 10.
       01  W-E PIC ZZZ9.
       01  V-E PIC ZZZ9.
       PROCEDURE DIVISION.
           INVOKE CALC "ADDTO" USING BY VALUE V BY REFERENCE W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE V TO V-E
           DISPLAY V-E
           STOP RUN.
       END PROGRAM MAINP.
