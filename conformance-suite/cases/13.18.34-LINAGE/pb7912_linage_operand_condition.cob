      *>--- conformance-case
      *> id: pb7912_linage_operand_condition
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-13.18.34.4-6, 2002-GR-13.16.32.3-6,
      *>    2014-GR-13.18.34.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11, A.4.12]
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
      *> The LINAGE operands are evaluated inside the statement,
      *> at the times §2023:13.18.34.4 GR6 b) lists
      *> (§2002:13.16.32.3 GR6 and §2014:13.18.34.3 GR6 have the
      *> same list): "At the completion of an OPEN statement with
      *> the OUTPUT phrase", during a WRITE with ADVANCING PAGE
      *> and during a WRITE that causes a page overflow. The
      *> operand is a BASED item with no address, so its
      *> evaluation sets EC-DATA-PTR-NULL, and the declarative of
      *> that condition is the applicable exception processing.
      *> The status it sees is an unsuccessful one, because no
      *> page size was obtained.
      *> One leg for each of the three times. Why each can fail:
      *> the program puts ?? in the FILE STATUS item before the
      *> statement, so a declarative that runs before the store
      *> shows ??, and one that runs with the status of an
      *> operation not yet known to have failed shows 00.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7912A.PRT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS LN LINES.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 BASED.
       01  THREE PIC 99 VALUE 3.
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
           DISPLAY "OPEN"
           MOVE "??" TO FS
           OPEN OUTPUT PRT
           CLOSE PRT
           DISPLAY "ADVANCING PAGE"
           SET ADDRESS OF LN TO ADDRESS OF THREE
           OPEN OUTPUT PRT
           MOVE "A" TO PR
           WRITE PR
           SET ADDRESS OF LN TO NULL
           MOVE "??" TO FS
           WRITE PR AFTER ADVANCING PAGE
           CLOSE PRT
           DISPLAY "OVERFLOW"
           SET ADDRESS OF LN TO ADDRESS OF THREE
           OPEN OUTPUT PRT
           SET ADDRESS OF LN TO NULL
           WRITE PR
           DISPLAY "LINE 2 " FS
           WRITE PR
           DISPLAY "LINE 3 " FS
           MOVE "??" TO FS
           WRITE PR
           CLOSE PRT
           DISPLAY "END"
           STOP RUN.
