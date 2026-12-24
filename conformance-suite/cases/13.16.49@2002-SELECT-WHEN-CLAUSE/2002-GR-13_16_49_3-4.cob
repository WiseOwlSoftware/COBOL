      *>--- conformance-case
      *> id: 2002-GR-13_16_49_3-4
      *> rules: [2002-GR-13.16.49.3-4, 2002-GR-13.16.49.3-1,
      *>    2002-GR-13.16.13.3-4]
      *> accept: [2002]
      *> requires: [A.3-27, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.3 GR4 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: SELECT WHEN clauses evaluated for READ ...
      *> when a CODE-SET clause or FORMAT clause is specified for the
      *> file. SELECT WHEN clauses in the file section have no effect
      *> for other statements; what the text leaves to the implementor,
      *> which this test does not show: GR5: 'The implementor shall
      *> specify whether a SELECT WHEN clause takes effect for READ,
      *> REWRITE, and WRITE statements under circumstances other than
      *> the processing of the CODE-SET and FORMAT clauses.' That
      *> was a file with neither clause; here IN-FILE has the CODE-
      *> SET clause, so GR1 applies; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). Portable
      *> form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit
      *> (§2002:9.1.12 p3), so the procedure ends with RESUME AT
      *> NEXT STATEMENT, whose transfer of control §2002:14.8.31.3
      *> GR2 defines.
      *> The value that indicates a record identification failure is 45
      *> (§2002:9.1.12.6 GR5). It is shown for a READ, a REWRITE and a
      *> WRITE of a record of type C, which no SELECT WHEN selects.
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
