      *>--- conformance-case
      *> id: pb7522-assign-using-subscript-bound
      *> rules: [GR-12.4.5.3-3, GR-8.4.2.3.4-2, GR-14.6.13.1.3-5,
      *>    GR-14.6.13.1.6-T13.13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - an ASSIGN USING subscript read at each OPEN is
      *> range-tested there like any other subscript. The OPEN
      *> associates the file with "the content of the data item
      *> referenced by data-name-1 in the runtime element that executes
      *> the OPEN, SORT, or MERGE statement" (§2023:12.4.5.3 GR3), and a
      *> subscript "greater than the highest permissible occurrence
      *> number" sets EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4 GR2), a fatal
      *> exception condition; with checking enabled and an applicable USE
      *> statement "the associated declarative is executed. If execution
      *> of the declarative completes normally the execution of the run
      *> unit is terminated abnormally" (§2023:14.6.13.1.3 GR5).
      *>   cite.py: OK  §2023:12.4.5.3 GR3, §2023:8.4.2.3.4 GR2
      *>   cite.py: OK  §2023:14.6.13.1.3 GR5, §2002:14.5.12.1.2 GR2
      *> The content's meaning is the implementor's (§2023:12.4.5.3
      *> GR4), so the test is not portable.
      *>
      *> Derived. With I = 2 the OPEN OUTPUT succeeds: OPEN 00. With
      *> I = 3 the next OPEN reads FN (3) and FN has 2 occurrences:
      *> EC-BOUND-SUBSCRIPT exists, the declarative displays BOUND and
      *> the exception-name (§2023:15.33 EXCEPTION-STATUS), and the run
      *> unit ends, so NOT REACHED is never displayed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522AB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN USING FN (I)
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  FN-TAB.
           05  FN PIC X(12) OCCURS 2 TIMES.
       01  FS PIC XX VALUE "--".
       01  I  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           MOVE "P7522B1.DAT" TO FN (1)
           MOVE "P7522B2.DAT" TO FN (2)
           OPEN OUTPUT SQF
           DISPLAY "OPEN " FS
           CLOSE SQF
           MOVE 3 TO I
           OPEN OUTPUT SQF
           DISPLAY "NOT REACHED " FS
           STOP RUN.
