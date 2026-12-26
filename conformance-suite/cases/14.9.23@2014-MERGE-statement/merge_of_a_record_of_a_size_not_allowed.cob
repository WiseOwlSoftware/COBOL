      *>--- conformance-case
      *> id: merge_of_a_record_of_a_size_not_allowed
      *> rules: [2014-GR-14.9.23.3-7, GR-14.9.24.4-7,
      *>    2002-GR-14.8.23.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR7 b: if the size of the record read is
      *> larger than the largest record allowed in the file description
      *> entry for file-name-1, or, with variable-length records in
      *> file-name-1, smaller than the smallest, "the
      *> EC-SORT-MERGE-RELEASE exception condition is set to exist and
      *> the execution of the MERGE statement is terminated". W1 and W2
      *> write a record of 2 and one of 9 characters. IN1 and IN2,
      *> which the MERGE reads, and SW allow 4 to 8. "The implementor
      *> defines which of the fixed-file attributes are validated
      *> during the execution of the OPEN statement" (§2014:14.9.26.3
      *> GR8), so a compiler may refuse to open the file under another
      *> size, status 39: the program asks first, and then displays the
      *> same line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSIZES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W1 ASSIGN TO "mrgsizes1.dat".
           SELECT W2 ASSIGN TO "mrgsizes2.dat".
           SELECT IN1 ASSIGN TO "mrgsizes1.dat" FILE STATUS IS S1.
           SELECT IN2 ASSIGN TO "mrgsizes2.dat" FILE STATUS IS S2.
           SELECT IN3 ASSIGN TO "mrgsizes3.dat".
           SELECT OUT1 ASSIGN TO "mrgsizes4.dat".
           SELECT SW ASSIGN TO "mrgsizes.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  W1 RECORD IS VARYING IN SIZE FROM 2 TO 9 CHARACTERS.
       01  W1-2 PIC X(2).
       01  W1-9 PIC X(9).
       FD  W2 RECORD IS VARYING IN SIZE FROM 2 TO 9 CHARACTERS.
       01  W2-2 PIC X(2).
       01  W2-9 PIC X(9).
       FD  IN1 RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  IN1-4 PIC X(4).
       01  IN1-8 PIC X(8).
       FD  IN2 RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  IN2-4 PIC X(4).
       01  IN2-8 PIC X(8).
       FD  IN3 RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  IN3-4 PIC X(4).
       01  IN3-8 PIC X(8).
       FD  OUT1 RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  OUT1-4 PIC X(4).
       01  OUT1-8 PIC X(8).
       SD  SW RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  SW-4 PIC X(4).
       01  SW-8.
           05 SW-K PIC 9(4).
           05 SW-D PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  RAISED PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-P.
           MOVE "Y" TO RAISED.
           RESUME AT NEXT STATEMENT.
       E-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IN1 IN2.
       E-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT W1 W2 IN3.
           MOVE "11" TO W1-2.
           WRITE W1-2.
           MOVE "222222222" TO W2-9.
           WRITE W2-9.
           MOVE "3333" TO IN3-4.
           WRITE IN3-4.
           CLOSE W1 W2 IN3.
           OPEN INPUT IN1.
           IF S1 = "39"
               MOVE "Y" TO RAISED
           ELSE
               CLOSE IN1
               PERFORM SMALLER-P
           END-IF.
           DISPLAY "SMALLER " RAISED.
           MOVE "N" TO RAISED.
           OPEN INPUT IN2.
           IF S2 = "39"
               MOVE "Y" TO RAISED
           ELSE
               CLOSE IN2
               PERFORM LARGER-P
           END-IF.
           DISPLAY "LARGER " RAISED.
           STOP RUN.
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       SMALLER-P.
           MERGE SW ON ASCENDING KEY SW-K
               USING IN1 IN3 GIVING OUT1.
           CONTINUE.
       LARGER-P.
           MERGE SW ON ASCENDING KEY SW-K
               USING IN2 IN3 GIVING OUT1.
           CONTINUE.
