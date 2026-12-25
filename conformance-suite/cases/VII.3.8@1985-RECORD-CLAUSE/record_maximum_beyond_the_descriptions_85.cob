      *>--- conformance-case
      *> id: record_maximum_beyond_the_descriptions_85
      *> rules: [1985-GR-VII.3.8.4-4, 1985-GR-VII.3.8.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR4: "Integer-3 specifies the maximum number of
      *> character positions in any record of the file." GR7 takes the
      *> greatest record description for the maximum only "If integer-3
      *> is not specified". Integer-3 is 12 and the one record
      *> description has 8 characters, so a WRITE with LEN 12 is within
      *> the maximum (GR10a: LEN is the size of the record) and gives
      *> 00. GR11: after the READ, LEN is "the number of character
      *> positions in the record just read", 12. The last four of the
      *> characters written lie past the record description, so only
      *> the first eight are shown, and the I-O status of the READ is
      *> not.
      *> A compiler that takes the maximum from the record description
      *> gives the WRITE 44, or writes 8 characters and shows LEN 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17RMAX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17rmax.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 2 TO 12 CHARACTERS
               DEPENDING ON LEN.
       01  R PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "--".
       01  LEN PIC 99.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ABCDEFGH" TO R.
           MOVE 12 TO LEN.
           WRITE R.
           DISPLAY "WRITE " ST.
           CLOSE F.
           MOVE 0 TO LEN.
           OPEN INPUT F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE LEN TO LEN-E.
           DISPLAY "LENGTH " LEN-E.
           DISPLAY "RECORD " R.
           CLOSE F.
           STOP RUN.
