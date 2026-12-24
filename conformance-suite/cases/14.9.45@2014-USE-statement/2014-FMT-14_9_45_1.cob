      *>--- conformance-case
      *> id: 2014-FMT-14_9_45_1
      *> rules: [2014-FMT-14.9.45.1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.1 (USE statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
           >>TURN EC-SIZE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEOPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CS101.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s101-nof1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT F2 ASSIGN TO "s101-nof2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 N PIC 9 VALUE 9.
       01 Z PIC 9 VALUE 0.
       01 OB USAGE OBJECT REFERENCE CS101.
       PROCEDURE DIVISION.
       DECLARATIVES.
       MIX-SEC SECTION.
           USE EC EC-SIZE-ZERO-DIVIDE
               EC-I-O FILE F1 FILE F2.
       MIX-P.
           DISPLAY "MIX " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           RESUME NEXT STATEMENT.
       OVF-SEC SECTION.
           USE EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       OVF-P.
           DISPLAY "OVF".
           RESUME NEXT STATEMENT.
       OBJ-SEC SECTION.
           USE EXCEPTION OBJECT CS101.
       OBJ-P.
           DISPLAY "OBJ".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DIVIDE N BY Z GIVING N.
           ADD 9 TO N.
           CLOSE F1.
           CLOSE F2.
           INVOKE CS101 "NEW" RETURNING OB.
           RAISE OB.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM USEOPT.
       IDENTIFICATION DIVISION.
       CLASS-ID. CS101 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CS101.
