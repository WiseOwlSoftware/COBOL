      *>--- conformance-case
      *> id: pb7912_select_when_condition
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-13.18.51.4-3, GR-13.18.51.4-4,
      *>    GR-9.1.13.7-5, GR-8.2.1-p11,
      *>    2002-GR-13.16.49.3-4, 2002-GR-9.1.12.6-5,
      *>    2014-GR-13.18.51.3-4, 2014-GR-9.1.12.6-5]
      *> accept: {from: 2002}
      *> requires: [A.3-34, A.4.8, A.4.9, A.4.12, A.4.13]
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
      *> The SELECT WHEN conditions are evaluated inside the
      *> statement: §2023:13.18.51.4 GR3 (§2002:13.16.49.3 GR3,
      *> §2014:13.18.51.3 GR3), at a READ and at a WRITE or
      *> REWRITE with the FILE phrase at every edition. The
      *> condition compares under a program collating sequence
      *> whose locale does not exist, so §2023:8.2.1 (§2002:8.2,
      *> §2014:8.2) sets EC-LOCALE-MISSING and the comparison has
      *> no truth value: no entry is selected. §2023:13.18.51.4
      *> GR4 (§2002:13.16.49.3 GR4, §2014:13.18.51.3 GR4): "If no
      *> record description entry is selected, the input-output
      *> operation is unsuccessful and the I-O status is set to a
      *> value indicating a record identification failure", which
      *> is 45 (§2023:9.1.13.7 GR5, §2002:9.1.12.6 GR5,
      *> §2014:9.1.12.6 GR5).
      *> After the unsuccessful READ no valid record position is
      *> established (§2023:14.9.30.4 GR18), so the next READ is
      *> 46 and evaluates no clause. The WRITE puts nothing in
      *> the file: the last leg counts one record.
      *> Why each leg can fail: the declarative sees the ??
      *> stored before the statement when it runs before the
      *> store; the READ after it reads on, or takes the second
      *> entry (SELECT WHEN OTHER), when the condition is taken
      *> as false.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS BAD.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           LOCALE XX IS "xx-NOWHERE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7912B.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "PB7912B.DAT"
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
              88 G-IS-A VALUE "A".
           05 G-T PIC X(4).
       01  G-B SELECT WHEN OTHER.
           05 G-BK PIC X.
           05 G-BT PIC X(4).
       WORKING-STORAGE SECTION.
       01  GS PIC XX.
       01  W PIC X(5) VALUE "ATWO ".
       01  N PIC 9 VALUE 0.
       01  E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED " GS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AONE " TO F-R
           WRITE F-R
           CLOSE F
           DISPLAY "READ"
           OPEN INPUT G
           MOVE "??" TO GS
           READ G END-READ
           DISPLAY "AFTER " GS
           READ G END-READ
           DISPLAY "NEXT " GS
           CLOSE G
           DISPLAY "WRITE"
           OPEN EXTEND G
           MOVE "??" TO GS
           WRITE FILE G FROM W
           DISPLAY "AFTER " GS
           CLOSE G
           OPEN INPUT F
           PERFORM UNTIL E = 1
               READ F AT END MOVE 1 TO E
                   NOT AT END ADD 1 TO N
               END-READ
           END-PERFORM
           CLOSE F
           DISPLAY "RECORDS " N
           STOP RUN.
