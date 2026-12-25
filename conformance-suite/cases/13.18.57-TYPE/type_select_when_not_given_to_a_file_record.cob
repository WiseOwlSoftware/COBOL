      *>--- conformance-case
      *> id: type_select_when_not_given_to_a_file_record
      *> rules: [2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1,
      *>    GR-13.18.57.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.3-32, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR1 (§2014:13.18.57.3 GR1, §2002:13.16.55.3
      *> GR1): the TYPE clause gives its subject the description of the
      *> type "excluding the level-number, name, alignment, and the
      *> GLOBAL, SELECT WHEN, and TYPEDEF clauses specified for
      *> type-name-1". T has the clause SELECT WHEN IS-A. The record FR
      *> of the file F has the type T and so no SELECT WHEN clause:
      *> it stands beside FR2, which has none either (all records of a
      *> file have the clause, or none), and a record with the tag B,
      *> for which IS-A is false, is written and read with status 00.
      *> Fails if FR has the SELECT WHEN clause of T: the entry FR2 is
      *> refused, or no record description is selected and the status is
      *> 45.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSELW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TYSELW.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           CODE-SET IS STD1.
       01  FR TYPE T.
       01  FR2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  T TYPEDEF SELECT WHEN IS-A.
           05  T-TAG PIC X.
               88  IS-A VALUE "A".
           05  T-VAL PIC X(3).
       01  F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "BXYZ" TO FR
           WRITE FR
           DISPLAY "WRITE " F-ST
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "READ  " F-ST
           IF IS-A
               DISPLAY "IS-A"
           ELSE
               DISPLAY "NOT IS-A, " T-VAL OF FR
           END-IF
           CLOSE F
           STOP RUN.
