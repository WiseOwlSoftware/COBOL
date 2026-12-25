      *>--- conformance-case
      *> id: read_line_sequential_pads_a_short_line
      *> rules: [GR-14.9.30.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR15: "For a line sequential file, if the
      *> number of bytes in the record that is read is less than the
      *> minimum size specified by the record description entries for
      *> file-name-1, the portion of the record area that is to the
      *> right of the last valid character read is padded with
      *> trailing spaces."
      *> The record description entry of L has five characters, the
      *> line two. The record area holds asterisks before the READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLSPAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "rdlspad.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD L RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS
           DEPENDING ON LEN.
       01 L-R PIC X(5).
       WORKING-STORAGE SECTION.
       01 LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT L
           MOVE 2 TO LEN
           MOVE "ABCDE" TO L-R
           WRITE L-R
           CLOSE L
           OPEN INPUT L
           MOVE ALL "*" TO L-R
           READ L
           DISPLAY "[" L-R "]"
           CLOSE L
           STOP RUN.
