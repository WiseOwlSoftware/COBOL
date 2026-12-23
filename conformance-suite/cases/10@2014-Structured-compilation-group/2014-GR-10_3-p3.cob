      *>--- conformance-case
      *> id: 2014-GR-10_3-p3
      *> rules: [2014-GR-10.3-p3, 2014-FMT-10.6.1, 2014-FMT-11.2.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.3 p3 (Structured compilation group). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       PROGRAM-ID. PROTO1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
       END PROGRAM PROTO1.
       FUNCTION-ID. FPRO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION RETURNING X.
       END FUNCTION FPRO.
       FUNCTION-ID. FPRO.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION RETURNING X.
           MOVE "fun" TO X.
       END FUNCTION FPRO.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "W".
       REPOSITORY.
           PROGRAM PROTO1
           FUNCTION FPRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       01 M GLOBAL PIC WW9.
       PROCEDURE DIVISION.
           CALL PROTO1 USING X
           DISPLAY FUNCTION FPRO
           MOVE 7 TO M
           CALL "INNR"
           STOP RUN.
       PROGRAM-ID. INNR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC WW9 VALUE "W8".
       PROCEDURE DIVISION.
           DISPLAY M FUNCTION FPRO
           MOVE 8 TO Q
           DISPLAY Q
           GOBACK.
       END PROGRAM INNR.
       END PROGRAM MAINP.
       PROGRAM-ID. PROTO1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
           DISPLAY "PROTO1 " X.
