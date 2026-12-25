      *>--- conformance-case
      *> id: read_previous_of_no_record
      *> rules: [2002-GR-9.1.11-3, 2014-GR-9.1.11-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2002:9.1.11 GR3: the file position indicator can indicate that
      *> "No next or previous logical record exists." The first READ
      *> PREVIOUS after the READ of record 2 gives record 1. No record
      *> precedes that one, so the next READ PREVIOUS meets the at end
      *> condition, I-O status 10, and so does the one of the other
      *> direction: after record 2 a READ NEXT finds none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. READPREV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "READPREV.DAT" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS K
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO K
           MOVE "ONE" TO R
           WRITE R INVALID KEY DISPLAY "W1 " ST END-WRITE
           MOVE 2 TO K
           MOVE "TWO" TO R
           WRITE R INVALID KEY DISPLAY "W2 " ST END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE 2 TO K
           READ F INVALID KEY DISPLAY "R2 " ST END-READ
           DISPLAY "RANDOM " R ST
           READ F PREVIOUS AT END DISPLAY "EARLY END" END-READ
           DISPLAY "PREVIOUS " R ST
           READ F PREVIOUS
               AT END DISPLAY "NO PREVIOUS " ST
               NOT AT END DISPLAY "FOUND " R
           END-READ
           CLOSE F
           OPEN INPUT F
           MOVE 2 TO K
           READ F INVALID KEY DISPLAY "R2 " ST END-READ
           READ F NEXT
               AT END DISPLAY "NO NEXT " ST
               NOT AT END DISPLAY "FOUND " R
           END-READ
           CLOSE F
           STOP RUN.
