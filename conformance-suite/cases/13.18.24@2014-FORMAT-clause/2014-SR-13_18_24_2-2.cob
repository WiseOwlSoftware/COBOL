      *>--- conformance-case
      *> id: 2014-SR-13_18_24_2-2
      *> rules: [2014-SR-13.18.24.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.2 SR2 (FORMAT clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7342 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMRENREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fm_renrec.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       01 F-REC.
           05 F-A PIC X(4).
           05 F-B PIC X(4).
       66 F-R RENAMES F-A THRU F-B.

       WORKING-STORAGE SECTION.
       01 WS-SRC.
           05 WS-A PIC X(4).
           05 WS-B PIC X(4).

       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
