      *>--- conformance-case
      *> id: pb7783_read_previous_length_prefix
      *> rules: [GR-12.4.5.11.4-4, DOC-A.1-150, 2002-DOC-B.3-25,
      *>    2014-SR-12.4.4.10.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The accepted twin of pb7783-read-previous-line-delimited-refused:
      *> its program with RECORD DELIMITER IS BINARY-SEQUENTIAL and a
      *> second READ PREVIOUS,
      *> the length prefix a sequential file has anyway (Annex A.1 item
      *> 150), which READ PREVIOUS reads in reverse order. "When
      *> PREVIOUS is specified on a READ statement the order is the
      *> reverse of the order in which the records were originally
      *> written" (§2002:9.1.8.1, the same words in 2014 and 2023).
      *> EXPECTED OUTPUT: two reads forward end at SECOND; the first
      *> READ PREVIOUS makes FIRST available; the second finds the
      *> beginning of the file, the at end condition (§2002:9.1.12.3
      *> item 1b), and displays EOF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7783B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7783b.dat"
               RECORD DELIMITER IS BINARY-SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD CONTAINS 2 TO 6 CHARACTERS.
       01 F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "FIRST" TO F-REC
           WRITE F-REC
           MOVE "SECOND" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F NEXT RECORD AT END DISPLAY "EOF" END-READ
           READ F NEXT RECORD AT END DISPLAY "EOF" END-READ
           DISPLAY F-REC
           READ F PREVIOUS RECORD AT END DISPLAY "EOF" END-READ
           DISPLAY F-REC
           READ F PREVIOUS RECORD AT END DISPLAY "EOF" END-READ
           CLOSE F
           STOP RUN.
