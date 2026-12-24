      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_7-2
      *> rules: [2002-GR-9.1.12-T1.7, 2014-GR-9.1.12-T1.6]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11, 2014-A.3-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 7 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12 Table 1 row 7 with §2002:9.1.12.9 GR1: a 9x
      *> status is implementor-defined; the implementor's own 9x (here
      *> WRITE of a character with no image in the CODE-SET) raises
      *> EC-I-O-IMP. Not portable: another processor may never give 9x.
       >>TURN EC-I-O-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOIMP9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr912t17.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F CODE-SET IS AL.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-IMP.
       D1-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-IMP"
               DISPLAY "USE " FS(1:1) " EC-I-O-IMP"
           ELSE
               DISPLAY "USE " FS(1:1) " OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT F
           MOVE X"C8C8C8C8" TO R
           WRITE R
           DISPLAY "NOT REACHED"
           STOP RUN.
