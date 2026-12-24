      *>--- conformance-case
      *> id: files_9_1_12-T1_7-2
      *> rules: [GR-9.1.13.1-p4]
      *> accept: {from: 2023}
      *> requires: [A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.12 (Files): an I-O status whose first digit is 7
      *> sets the record-content exception condition. The DISPLAY lines
      *> of its .out are what that requires of this program.
       >>TURN EC-I-O-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOIMP9X3.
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
