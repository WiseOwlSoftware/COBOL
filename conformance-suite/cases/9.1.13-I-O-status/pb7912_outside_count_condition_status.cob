      *>--- conformance-case
      *> id: pb7912_outside_count_condition_status
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-9.1.13.7-5, 2002-GR-9.1.12.6-5,
      *>    2014-GR-9.1.12.6-5]
      *> accept: {from: 2002}
      *> requires: [A.3-34, A.3-35, A.4.8, A.4.12, A.4.13]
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
      *> The record has as many occurrences as the value of the
      *> DEPENDING ON item (§2023:13.18.38.4 GR7,
      *> §2002:13.16.36.3 GR7, §2014:13.18.38.3 GR7), and the
      *> FORMAT clause formats them, so a WRITE with the FILE
      *> phrase, whose FROM operand holds no such table, reads
      *> the item inside the statement. The item is outside
      *> the record and is a BASED item with no address: its
      *> evaluation sets EC-DATA-PTR-NULL, and the declarative of
      *> that condition is the applicable exception processing.
      *> The status it sees is an unsuccessful one, and not 45:
      *> the file has one record description entry and no SELECT
      *> WHEN clause, and 45 says that "no record description
      *> entry was selected" (§2023:9.1.13.7 GR5, §2002:9.1.12.6
      *> GR5, §2014:9.1.12.6 GR5).
      *> Legs: a WRITE, and the WRITE statements of a SORT with
      *> GIVING. The last leg reads the file of the first: the
      *> unsuccessful WRITE added no record.
      *> Why each can fail: ?? is the value before the statement,
      *> and 00 that of the OPEN the SORT made.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7912G.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT G ASSIGN TO "PB7912G.OUT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT S ASSIGN TO "PB7912G.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  R.
           05 K PIC X.
           05 T PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  GR.
           05 GK PIC X.
           05 GT PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
       SD  S.
       01  SR PIC X(9).
       WORKING-STORAGE SECTION.
       01  N PIC 9 BASED.
       01  TWO PIC 9 VALUE 2.
       01  FS PIC XX.
       01  A PIC X(9) VALUE "Axxyyzzww".
       01  B PIC X(9) VALUE "Bxxyyzzww".
       01  E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           IF FS = "??" OR FS = "45" OR FS (1:1) = "0"
               DISPLAY "HANDLED, STATUS " FS
           ELSE
               DISPLAY "HANDLED, UNSUCCESSFUL"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           SET ADDRESS OF N TO ADDRESS OF TWO
           WRITE FILE F FROM A
           DISPLAY "FIRST " FS
           CLOSE F
           DISPLAY "WRITE"
           OPEN EXTEND F
           SET ADDRESS OF N TO NULL
           MOVE "??" TO FS
           WRITE FILE F FROM B
           CLOSE F
           DISPLAY "SORT"
           MOVE "??" TO FS
           SORT S ON ASCENDING KEY SR
               INPUT PROCEDURE IS P-S GIVING G
           DISPLAY "FILE"
           SET ADDRESS OF N TO ADDRESS OF TWO
           OPEN INPUT F
           PERFORM UNTIL E = 1
               READ F AT END MOVE 1 TO E
                   NOT AT END DISPLAY K T (1) T (2)
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
       P-S SECTION.
       P-P.
           MOVE A TO SR
           RELEASE SR.
