      *>--- conformance-case
      *> id: pb8000_select_when_range_invalid
      *> rules: [GR-14.7.8-2, 2002-GR-14.6.7-2,
      *>    2014-GR-14.7.7-2, GR-13.18.51.4-3,
      *>    2002-GR-13.16.49.3-3, 2014-GR-13.18.51.3-3]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.3-34, A.4.8, A.4.9, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.7.8 GR2 (§2002:14.6.7 GR2, §2014:14.7.7 GR2):
      *> "When the value of literal-1 is greater than the value
      *> of literal-2 in the collating sequence in effect at
      *> runtime, the EC-RANGE-INVALID exception condition is set
      *> to exist, and, upon completion of any exception
      *> processing, execution proceeds as if the range of values
      *> were empty." The range is "B" THRU "a" IN the alphabet
      *> of the locale en-US, where every form of a letter
      *> precedes the next letter, so "B" is greater than "a".
      *> The statement that evaluates the range is a READ, and
      *> then a WRITE with the FILE phrase, whose record G-A is
      *> selected WHEN the condition-name is true
      *> (§2023:13.18.51.4 GR3; §2002:13.16.49.3 GR3;
      *> §2014:13.18.51.3 GR3). The range is empty, so the entry
      *> with SELECT WHEN OTHER is selected and the statement is
      *> successful. With the checking off the outcome is the
      *> same and nothing is handled.
      *> Why it can fail: the condition is written in the data
      *> division, so its checking is that of the statement which
      *> evaluates it; a condition not raised there leaves out
      *> the HANDLED lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8000A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1
           ALPHABET US IS LOCALE XX
           LOCALE XX IS "en-US".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8000A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "PB8000A.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-R SELECT WHEN OTHER.
           05 F-K PIC X.
           05 F-T PIC X(4).
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  G-A SELECT WHEN G-IS-A.
           05 G-K PIC X.
              88 G-IS-A VALUE "B" THRU "a" IN US.
           05 G-T PIC X(4).
       01  G-B SELECT WHEN OTHER.
           05 G-BK PIC X.
           05 G-BT PIC X(4).
       WORKING-STORAGE SECTION.
       01  GS PIC XX.
       01  W PIC X(5) VALUE "CTWO ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       H-P.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "CONE " TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT G
           DISPLAY "NOT CHECKED"
           READ G END-READ
           DISPLAY "READ " GS " " G-BT
           CLOSE G
       >>TURN EC-RANGE-INVALID CHECKING ON
           OPEN INPUT G
           DISPLAY "CHECKED"
           READ G END-READ
           DISPLAY "READ " GS " " G-BT
           CLOSE G
           OPEN EXTEND G
           WRITE FILE G FROM W
           DISPLAY "WRITE " GS
           CLOSE G
           STOP RUN.
