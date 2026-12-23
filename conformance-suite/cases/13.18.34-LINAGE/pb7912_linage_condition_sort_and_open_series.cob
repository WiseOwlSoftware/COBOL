      *>--- conformance-case
      *> id: pb7912_linage_condition_sort_and_open_series
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-13.18.34.4-6, GR-14.9.27.4-20,
      *>    GR-14.9.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.11, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.1 (§2002:9.1.12 and §2014:9.1.12 say the
      *> same of "any applicable USE EXCEPTION procedure"): "The
      *> value of the I-O status is set during the execution of a
      *> CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or
      *> WRITE statement and prior to the execution of any
      *> imperative statement associated with that input-output
      *> statement or prior to the execution of any applicable
      *> exception processing statements."
      *> The OPEN is executed for each file of the statement as a
      *> separate OPEN statement (§2023:14.9.27.4 GR20;
      *> §2002:14.8.26.3 and §2014:14.9.26.3 have the rule too),
      *> and a SORT with the GIVING phrase executes one for the
      *> file it names (§2023:14.9.40.4 GR15). The file PRT has a
      *> LINAGE operand with no address, so its OPEN sets
      *> EC-DATA-PTR-NULL.
      *> PLAIN FIRST: PLN is open when the condition is set, PRT
      *> is unsuccessful. PRINT FIRST: PRT is unsuccessful; the
      *> OPEN of PLN has not begun when the declarative runs, so
      *> its item keeps ??, and it is the statement the RESUME
      *> continues with (§2023:14.9.27.4 GR20): 00 after it.
      *> SORT: PRT is unsuccessful, and PLN, which the SORT does
      *> not name, keeps ??.
      *> Why each leg can fail: a store of one file's status for
      *> the whole statement, or of none.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INF ASSIGN TO "PB7912D.IN"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PLN ASSIGN TO "PB7912D.PL"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PS.
           SELECT PRT ASSIGN TO "PB7912D.PRT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT SRT ASSIGN TO "PB7912D.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  INF.
       01  IR PIC X(4).
       FD  PLN.
       01  PLR PIC X(4).
       FD  PRT LINAGE IS LN LINES.
       01  PR PIC X(4).
       SD  SRT.
       01  SR PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 BASED.
       01  FS PIC XX.
       01  PS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           IF FS = "??" OR FS (1:1) = "0"
               DISPLAY "HANDLED, STATUS " FS
           ELSE
               DISPLAY "HANDLED, UNSUCCESSFUL"
           END-IF
           DISPLAY "PLN " PS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT INF
           MOVE "B" TO IR
           WRITE IR
           CLOSE INF
           DISPLAY "PLAIN FIRST"
           MOVE "??" TO FS PS
           OPEN OUTPUT PLN PRT
           CLOSE PRT PLN
           DISPLAY "PRINT FIRST"
           MOVE "??" TO FS PS
           OPEN OUTPUT PRT PLN
           DISPLAY "PLN " PS
           CLOSE PRT PLN
           DISPLAY "SORT"
           MOVE "??" TO FS PS
           SORT SRT ON ASCENDING KEY SR USING INF GIVING PRT
           DISPLAY "END"
           STOP RUN.
