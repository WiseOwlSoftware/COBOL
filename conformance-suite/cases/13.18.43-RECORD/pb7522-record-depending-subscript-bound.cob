      *>--- conformance-case
      *> id: pb7522-record-depending-subscript-bound
      *> rules: [GR-13.18.43.4-13, GR-8.4.2.3.4-2, GR-14.6.13.1.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a RECORD DEPENDING ON subscript read at each
      *> WRITE is range-tested there like any other subscript. "During
      *> the execution of a RELEASE, REWRITE, or WRITE statement, the
      *> number of bytes in the record is determined ... by the content
      *> of the data item referenced by data-name-1" (§2023:13.18.43.4
      *> GR13), and a subscript "greater than the highest permissible
      *> occurrence number" sets EC-BOUND-SUBSCRIPT (§2023:8.4.2.3.4
      *> GR2), a fatal exception condition; with checking enabled and an
      *> applicable USE statement "the associated declarative is
      *> executed. If execution of the declarative completes normally
      *> the execution of the run unit is terminated abnormally"
      *> (§2023:14.6.13.1.3 GR5).
      *>   cite.py: OK  §2023:13.18.43.4 GR13, §2023:8.4.2.3.4 GR2
      *>   cite.py: OK  §2023:14.6.13.1.3 GR5, §2002:14.5.12.1.2 GR2
      *>
      *> Derived. With I = 2 the WRITE writes LN (2) = 4 bytes and stores
      *> "00": W 00. With I = 4 the next WRITE reads LN (4), and LN has 3
      *> occurrences: EC-BOUND-SUBSCRIPT exists, the declarative
      *> displays BOUND and the exception-name (§2023:15.33
      *> EXCEPTION-STATUS), and the run unit ends, so NOT REACHED is
      *> never displayed.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522RB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb7522-record-depending-bound.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF RECORD IS VARYING IN SIZE FROM 1 TO 8
               DEPENDING ON LN (I).
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN-TAB.
           05  LN PIC 9 OCCURS 3 TIMES.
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
           MOVE 4 TO LN (2)
           OPEN OUTPUT SQF
           MOVE "ABCDEFGH" TO SQ-REC
           WRITE SQ-REC
           DISPLAY "W " FS
           MOVE 4 TO I
           WRITE SQ-REC
           DISPLAY "NOT REACHED " FS
           STOP RUN.
