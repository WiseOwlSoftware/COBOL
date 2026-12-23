      *>--- conformance-case
      *> id: pb7912_condition_status_values
      *> rules: [GR-9.1.13.11-1, 2002-GR-9.1.12.9-1,
      *>    2014-GR-9.1.12.9-1, GR-13.18.34.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> WiseOwl COBOL's determination D-IO-EVALUATED-CONDITION
      *> (docs/conformance): the I-O status of an input-output
      *> statement that an exception condition ends before the
      *> operation has a status of its own is the
      *> implementor-defined 9B (§2023:9.1.13.11 GR1,
      *> §2002:9.1.12.9 GR1, §2014:9.1.12.9 GR1), and that of a
      *> statement whose LINAGE operands gave no value is 90, the
      *> LINAGE value violation: the LINAGE-COUNTER is 0 and
      *> stays 0, and each later WRITE is 90 and sets
      *> EC-I-O-LINAGE, until the file is closed
      *> (§2023:13.18.34.4 GR6 b). After the CLOSE the file opens
      *> again.
      *> Neither is a permanent error: the WRITE after the one
      *> that ended with 9B is successful.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7912F.PRT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT R ASSIGN TO "PB7912F.REL"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS LN LINES.
       01  PR PIC X(10).
       FD  R.
       01  RR PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 BASED.
       01  RK PIC 99 BASED.
       01  THREE PIC 99 VALUE 3.
       01  FS PIC XX.
       01  LC PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           DISPLAY "HANDLED " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "??" TO FS
           OPEN OUTPUT PRT
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "COUNTER " LC
           SET ADDRESS OF LN TO ADDRESS OF THREE
           MOVE "A" TO PR
           WRITE PR
           DISPLAY "WRITE " FS
           CLOSE PRT
           DISPLAY "CLOSE " FS
           OPEN OUTPUT PRT
           WRITE PR
           DISPLAY "AGAIN " FS
           CLOSE PRT
           OPEN OUTPUT R
           MOVE "X" TO RR
           WRITE RR
           DISPLAY "AFTER " FS
           SET ADDRESS OF RK TO ADDRESS OF THREE
           WRITE RR
           DISPLAY "AFTER " FS
           CLOSE R
           STOP RUN.
