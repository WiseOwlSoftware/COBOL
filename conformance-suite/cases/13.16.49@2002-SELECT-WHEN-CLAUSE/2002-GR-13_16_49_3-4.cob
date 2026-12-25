      *>--- conformance-case
      *> id: 2002-GR-13_16_49_3-4
      *> rules: [2002-GR-13.16.49.3-4, 2002-GR-13.16.49.3-1,
      *>    2002-GR-13.16.13.3-4, 2002-GR-9.1.12.6-5]
      *> accept: [2002]
      *> requires: [A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.3 GR4: "If no record description entry is
      *> selected, the input-output operation is unsuccessful and the
      *> I-O status is set to a value indicating a record
      *> identification failure". The value is 45 (§2002:9.1.12.6 GR5).
      *> §2002:13.16.13.3 GR4: "If record description entries
      *> associated with the file contain a SELECT WHEN clause, a
      *> record description entry is selected by evaluation of those
      *> SELECT WHEN clauses". IN-FILE has the CODE-SET clause and two
      *> record descriptions, for the types A and B. A record of type
      *> C, which neither of them selects, is read, rewritten and
      *> written: each statement has status 45. The records of type A
      *> have status 00, so the clauses are evaluated for the three
      *> statements (§2002:13.16.49.3 GR1).
      *> A compiler that does not evaluate the clauses, or falls back
      *> on one of the descriptions, displays 00 for READ2, REWRITE or
      *> WRITE2. One that refuses every record displays 45 for READ1
      *> and WRITE1.
      *> After the USE procedure of a fatal condition the implementor
      *> may continue or terminate the run unit (§2002:9.1.12 p3), so
      *> the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "SWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS OUT-STAT.
           SELECT IN-FILE ASSIGN TO "SWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IN-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           CODE-SET IS STD1.
       01  OUT-REC PIC X(10).
       FD  IN-FILE
           CODE-SET IS STD1.
       01  REC-A SELECT WHEN IS-A.
           05  REC-TYPE PIC X.
               88  IS-A VALUE "A".
               88  IS-B VALUE "B".
           05  A-DATA PIC X(9).
       01  REC-B SELECT WHEN IS-B.
           05  FILLER PIC X.
           05  B-DATA PIC X(9).
       WORKING-STORAGE SECTION.
       01  OUT-STAT PIC XX.
       01  IN-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IN-FILE.
       IN-ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "AFIRSTREC" TO OUT-REC
           WRITE OUT-REC
           MOVE "CNOMATCH " TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY "READ1 " IN-STAT " " A-DATA
           READ IN-FILE
           DISPLAY "READ2 " IN-STAT
           CLOSE IN-FILE
           OPEN I-O IN-FILE
           READ IN-FILE
           MOVE "C" TO REC-TYPE
           REWRITE REC-A
           DISPLAY "REWRITE " IN-STAT
           CLOSE IN-FILE
           OPEN OUTPUT IN-FILE
           MOVE "ANOTHER   " TO REC-A
           WRITE REC-A
           DISPLAY "WRITE1 " IN-STAT
           MOVE "C" TO REC-TYPE
           WRITE REC-A
           DISPLAY "WRITE2 " IN-STAT
           CLOSE IN-FILE
           STOP RUN.
