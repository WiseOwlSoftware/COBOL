      *>--- conformance-case
      *> id: suite14_ec_i_o_imp_is_an_exception_name
      *> rules: [2014-GR-14.6.12.1.5-T14.39,
      *>    2002-GR-14.5.12.1.5-T14.29]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5, Table 14: "EC-I-O-IMP | Imp | I-O status
      *> "9x"". The implementor says which statuses begin with 9, so no
      *> statement here sets one. The TURN directive and the USE
      *> statement name the condition, and FS is 00 after the OPEN: the
      *> procedure does not run. A compiler without the name refuses
      *> the program.
       >>TURN EC-I-O-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14IMP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S14IMP.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-IMP.
       D-1-P.
           DISPLAY "USE EC-I-O-IMP".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "OPEN " FS
           CLOSE F
           STOP RUN.
