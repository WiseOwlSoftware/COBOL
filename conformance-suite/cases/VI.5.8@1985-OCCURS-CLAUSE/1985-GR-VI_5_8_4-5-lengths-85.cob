      *>--- conformance-case
      *> id: 1985-GR-VI_5_8_4-5-lengths-85
      *> rules: [1985-GR-VI.5.8.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR5: "If format 2 is specified in a record
      *> description entry and the associated file description or
      *> sort-merge description entry contains the VARYING phrase of the
      *> RECORD clause, the records are variable length. If the
      *> DEPENDING ON phrase of the RECORD clause is not specified, the
      *> content of the data item referenced by data-name-1 of the
      *> OCCURS clause must be set to the number of occurrences to be
      *> written before the execution of any RELEASE, REWRITE, or WRITE
      *> statement."
      *> The records are written with 2, 5 and 1 occurrences of two
      *> characters after one digit: 5, 11 and 3 characters. The file is
      *> read through another file description entry of the same record
      *> sizes, whose DEPENDING ON phrase shows the length of the record
      *> read (§1985:VII.3.8.4 GR11: "the contents of the data item
      *> referenced by data-name-1 will indicate the number of character
      *> positions in the record just read").
      *> Records of one fixed length would give 11 three times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5LEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-OUT ASSIGN TO "p5len.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F-IN ASSIGN TO "p5len.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F-OUT
           RECORD IS VARYING IN SIZE FROM 3 TO 11 CHARACTERS.
       01  O-REC.
           05  O-N PIC 9.
           05  O-ITEM PIC X(2) OCCURS 1 TO 5 TIMES DEPENDING ON O-N.
       FD  F-IN
           RECORD IS VARYING IN SIZE FROM 3 TO 11 CHARACTERS
               DEPENDING ON R-LEN.
       01  I-REC PIC X(11).
       WORKING-STORAGE SECTION.
       01  R-LEN PIC 9(2).
       01  R-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-OUT.
           MOVE 2 TO O-N.
           MOVE "AB" TO O-ITEM (1).
           MOVE "CD" TO O-ITEM (2).
           WRITE O-REC.
           MOVE 5 TO O-N.
           MOVE "EF" TO O-ITEM (1).
           MOVE "GH" TO O-ITEM (2).
           MOVE "IJ" TO O-ITEM (3).
           MOVE "KL" TO O-ITEM (4).
           MOVE "MN" TO O-ITEM (5).
           WRITE O-REC.
           MOVE 1 TO O-N.
           MOVE "OP" TO O-ITEM (1).
           WRITE O-REC.
           CLOSE F-OUT.
           OPEN INPUT F-IN.
           PERFORM READ-ONE 3 TIMES.
           CLOSE F-IN.
           STOP RUN.
       READ-ONE.
           READ F-IN AT END DISPLAY "AT END".
           MOVE R-LEN TO R-LEN-E.
           DISPLAY R-LEN-E " " I-REC (1:R-LEN).
