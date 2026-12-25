      *>--- conformance-case
      *> id: 2002-SR-10_5_2-5
      *> rules: [2002-SR-10.5.2-5, 2014-SR-10.6.2-4, 2002-FMT-10.5.1,
      *>    2014-FMT-10.6.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:10.5.2 SR5 (COBOL compilation group). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). The definition of
      *> ADDTWO has the prototype's DECIMAL-POINT clause, which is part
      *> of the signature SR2 requires to be the same (§2002:8.13).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTWO IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A B R.
       END PROGRAM ADDTWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADDTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 12.
       01 Y PIC 9(3) VALUE 30.
       01 Z PIC 9(4) VALUE 0.
       01  Z-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL ADDTWO USING X Y Z
           END-CALL
           MOVE Z TO Z-E
           DISPLAY Z-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(3).
       01 B PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING A B R.
           COMPUTE R = A + B
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM ADDTWO.
