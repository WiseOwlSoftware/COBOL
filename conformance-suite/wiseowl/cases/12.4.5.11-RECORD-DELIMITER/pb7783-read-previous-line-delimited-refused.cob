      *>--- conformance-case
      *> id: pb7783-read-previous-line-delimited-refused
      *> rules: [GR-12.4.5.11.4-4, SR-14.9.30.3-7, DOC-A.1-150,
      *>    2002-DOC-B.3-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> COBOL-2002 and COBOL-2014 have no line sequential file and no
      *> rule like §2023:14.9.30.3 SR7. LINE-SEQUENTIAL is a
      *> feature-name of this implementation for the RECORD DELIMITER
      *> clause (Annex A.1 item 150), and it does not read the file it
      *> frames in reverse order. The PREVIOUS phrase is
      *> processor-dependent (§2002:B.3 item 25, §2014:A.3 item 33), so
      *> READ PREVIOUS is refused as a documented limit, by that name
      *> and that item (kb/Work PB7783). At 2023 the file is a line
      *> sequential file and SR7 forbids the phrase. The accepted twin,
      *> pb7783_read_previous_length_prefix, reads back once more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7783A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7783a.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL.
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
           CLOSE F
           STOP RUN.
