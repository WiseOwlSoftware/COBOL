      *>--- conformance-case
      *> id: write_file_size_of_a_national_item
      *> rules: [2002-GR-14.8.47.3-14, 2014-GR-14.9.47.3-15,
      *>    GR-14.9.51.4-14]
      *> accept: {from: 2002}
      *> requires: [A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> ISO 14.9.51.4 GR14: "The number of bytes in the runtime
      *> representation of literal-1, the data item referenced by
      *> identifier-1" ... "shall not be larger than the largest or
      *> smaller than the smallest number of bytes allowed by the RECORD
      *> IS VARYING clause"; else the I-O status is '44'. The largest
      *> size is 6. The implementor chooses the bytes of a national
      *> character, so BYTE-LENGTH says which status is owed: N4 has 4
      *> characters and, with 2 bytes each, 8 bytes: 44. N1, one
      *> character, is within the range: 00. A4, an alphanumeric item of
      *> as many characters as N4, is always within it.
      *> Fails if the size is counted in characters: N4 then gives 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRNATSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "WRNATSZ.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01 R1 PIC X.
       01 R6 PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 OWED PIC XX.
       01 N1 PIC N VALUE N"A".
       01 N4 PIC N(4) VALUE N"ABCD".
       01 A4 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       IO-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       IO-MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM A4
           DISPLAY "ALPHANUMERIC " FS
           WRITE FILE F FROM N1
           DISPLAY "ONE NATIONAL " FS
           MOVE "00" TO OWED
           IF FUNCTION BYTE-LENGTH (N4) > 6
               MOVE "44" TO OWED
           END-IF
           WRITE FILE F FROM N4
           IF FS = OWED
               DISPLAY "FOUR NATIONAL AS OWED"
           ELSE
               DISPLAY "FOUR NATIONAL " FS " OWED " OWED
           END-IF
           CLOSE F
           STOP RUN.
