      *>--- conformance-case
      *> id: pb7912_operand_condition_status
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-14.9.51.4-5, GR-14.9.30.4-18,
      *>    GR-14.9.41.4-7]
      *> accept: {from: 2002}
      *> requires: [A.3-31, A.3-32, A.3-35, A.4.12]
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
      *> An operand of the statement whose evaluation sets an
      *> exception condition is evaluated during the execution of
      *> the statement, so the status is set before the
      *> declarative of the condition runs, and it is
      *> unsuccessful: no record was written, read, positioned to
      *> or deleted and no file was opened. The operands are
      *> BASED items with no address (EC-DATA-PTR-NULL): the
      *> RELATIVE KEY item of a WRITE, REWRITE, DELETE, START and
      *> READ, the ASSIGN USING item of an OPEN and the RECORD
      *> VARYING DEPENDING item of a WRITE.
      *> WRITE FROM is the control: §2023:14.9.51.4 GR5
      *> (§2002:14.8.47.3 GR3, §2014:14.9.47.3 GR3) makes it
      *> equivalent to a MOVE statement followed by the same
      *> WRITE statement without the phrase, and the condition is
      *> that MOVE statement's, so the WRITE has not begun and
      *> the item keeps the ?? the program stored.
      *> READ LENGTH is the other: the READ made the record
      *> available, so its status is 00 before the DEPENDING item
      *> is stored into.
      *> NEXT: an unsuccessful START (§2023:14.9.41.4 GR7) or
      *> READ (§2023:14.9.30.4 GR18) leaves no valid record
      *> position, so a READ NEXT is 46 (§2023:9.1.13.7 GR6). Why
      *> each leg can fail: a declarative that runs before the
      *> store shows ??; a READ NEXT that finds a position shows
      *> 00.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "PB7912C.REL"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT V ASSIGN TO "PB7912C.VAR"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT D ASSIGN USING DN
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  R.
       01  RR PIC X(4).
       FD  V RECORD IS VARYING IN SIZE FROM 1 TO 10
           DEPENDING ON VL.
       01  VR PIC X(10).
       FD  D.
       01  DR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 99 BASED.
       01  VL PIC 99 BASED.
       01  DN PIC X(9) BASED.
       01  SRC PIC X(4) BASED.
       01  K PIC 99.
       01  FIVE PIC 99 VALUE 5.
       01  FS PIC XX.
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
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET ADDRESS OF RK TO ADDRESS OF K
           OPEN OUTPUT R
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               MOVE K TO RR
               WRITE RR
           END-PERFORM
           CLOSE R
           OPEN I-O R
           MOVE 1 TO K
           READ R
           DISPLAY "READ 1 " FS
           SET ADDRESS OF RK TO NULL
           DISPLAY "WRITE FROM"
           MOVE "??" TO FS
           WRITE RR FROM SRC
           DISPLAY "WRITE"
           MOVE "??" TO FS
           WRITE RR FROM "X"
           DISPLAY "REWRITE"
           MOVE "??" TO FS
           REWRITE RR
           DISPLAY "DELETE"
           MOVE "??" TO FS
           DELETE R
           DISPLAY "START"
           MOVE "??" TO FS
           START R KEY IS > RK
           SET ADDRESS OF RK TO ADDRESS OF K
           READ R NEXT END-READ
           DISPLAY "NEXT " FS
           MOVE 1 TO K
           READ R
           DISPLAY "READ 1 " FS
           SET ADDRESS OF RK TO NULL
           DISPLAY "READ"
           MOVE "??" TO FS
           READ R INVALID KEY DISPLAY "INVALID KEY" END-READ
           SET ADDRESS OF RK TO ADDRESS OF K
           READ R NEXT END-READ
           DISPLAY "NEXT " FS
           CLOSE R
           DISPLAY "OPEN"
           MOVE "??" TO FS
           OPEN INPUT D
           DISPLAY "WRITE LENGTH"
           OPEN OUTPUT V
           MOVE "ABCDE" TO VR
           MOVE "??" TO FS
           WRITE VR
           SET ADDRESS OF VL TO ADDRESS OF FIVE
           WRITE VR
           DISPLAY "WRITTEN " FS
           CLOSE V
           OPEN INPUT V
           SET ADDRESS OF VL TO NULL
           DISPLAY "READ LENGTH"
           MOVE "??" TO FS
           READ V
           READ V AT END DISPLAY "ONE RECORD" END-READ
           CLOSE V
           DISPLAY "END"
           STOP RUN.
