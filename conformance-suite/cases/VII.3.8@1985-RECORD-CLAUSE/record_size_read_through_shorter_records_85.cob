      *>--- conformance-case
      *> id: record_size_read_through_shorter_records_85
      *> rules: [1985-GR-VII.3.8.4-1]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the minimum and the maximum logical record size
      *> are
      *>   fixed file attributes (§1985:III, Fixed File Attributes), so
      *>   an implementation may refuse the second description of the
      *>   file with I-O status 39, and it may keep control information
      *>   between the records.
      *> §1985:VII.3.8.4 GR1: "If the RECORD clause is not specified,
      *> the size of each data record is completely defined in the
      *> record description entry." The file has no RECORD clause and
      *> its record has 8 characters: two records are written, and they
      *> are the 16 characters of the file. A second description of the
      *> file has records of 4 characters, so it reads four records and
      *> then the at end condition. If the records had another size
      *> (padded, or cut), the second description would show other
      *> pieces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F8 ASSIGN TO "RECSZ48.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO "RECSZ48.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F8.
       01  R8 PIC X(8).
       FD  F4.
       01  R4 PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F8.
           MOVE "ABCDE123" TO R8.
           WRITE R8.
           MOVE "FGHIJ456" TO R8.
           WRITE R8.
           CLOSE F8.
           OPEN INPUT F4.
           PERFORM UNTIL EOF-SW = "Y"
               READ F4
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY R4
               END-READ
           END-PERFORM.
           DISPLAY "AT END".
           CLOSE F4.
           STOP RUN.
