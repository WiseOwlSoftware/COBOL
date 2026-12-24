      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_7-2
      *> rules: [2002-GR-9.1.12-T1.7, 2014-GR-9.1.12-T1.6]
      *> accept: [2002, 2014]
      *> requires: [A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.9 GR1: "The value of x is defined by the
      *> implementor". Table 1 ties the exception EC-I-O-IMP to these
      *> statuses. WiseOwl COBOL's determination
      *> (docs/conformance/10/2002-DOC-B.1-86.md): a WRITE of a
      *> character that the CODE-SET alphabet STANDARD-1 does not hold
      *> gives such a status. The WRITE sets the condition, the
      *> declarative for EC-I-O-IMP runs, and the run unit ends after
      *> it. The rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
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
