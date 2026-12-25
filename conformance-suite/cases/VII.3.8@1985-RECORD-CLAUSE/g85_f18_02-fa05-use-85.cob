      *>--- conformance-case
      *> id: g85_f18_02-fa05-use-85
      *> rules: [1985-GR-VII.3.8.4-5, 1985-GR-VI.5.8.4-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR5: "The minimum number of table elements
      *> described in the record is used in the summation above"
      *> §1985:VII.3.8.4 GR10: "the output statement is unsuccessful"
      *> The record size of a table record counts the minimum
      *> (maximum) number of elements: with OCCURS 1 TO 4 of two
      *> characters the sizes are 6 and 12, so a record of 05
      *> characters, smaller than the minimum 6 (one table element),
      *> is refused 44.
      *> Sibling of the withdrawn g85_f18_02 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F180205.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g85f1802u05.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           RECORD IS VARYING IN SIZE DEPENDING ON LA.
       01  RA.
           05 RA-A PIC X(3).
           05 RA-B REDEFINES RA-A PIC 9(3).
           05 RA-N PIC 9.
           05 RA-T PIC X(2) OCCURS 1 TO 4 TIMES DEPENDING ON RA-N.
       66  RA-R RENAMES RA-A THRU RA-N.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LA PIC 99.
       01  K  PIC 9.
       01  K-E PIC X.
       01  LA-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       D1-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FA.
           MOVE 6 TO LA.
           PERFORM FILL-RA.
           WRITE RA.
           DISPLAY "FA 06 " FS.
           MOVE 12 TO LA.
           PERFORM FILL-RA.
           WRITE RA.
           DISPLAY "FA 12 " FS.
           CLOSE FA.
           OPEN INPUT FA.
           MOVE 0 TO K.
       P1.
           READ FA AT END GO TO P2.
           ADD 1 TO K.
           MOVE K TO K-E
           MOVE LA TO LA-E
           DISPLAY "A" K-E " " LA-E " " RA (1:LA).
           GO TO P1.
       P2.
           MOVE K TO K-E
           DISPLAY "FA END " K-E.
           CLOSE FA.
           OPEN OUTPUT FA.
           MOVE 05 TO LA.
           PERFORM FILL-RA.
           WRITE RA.
           DISPLAY "UNREACHED".
           STOP RUN.
       FILL-RA.
           MOVE "ABC" TO RA-A.
           MOVE 4 TO RA-N.
           MOVE "11" TO RA-T (1).
           MOVE "22" TO RA-T (2).
           MOVE "33" TO RA-T (3).
           MOVE "44" TO RA-T (4).
