      *>--- conformance-case
      *> id: suite14_write_file_same_record_area
      *> rules: [2014-GR-14.9.47.3-5, GR-14.9.51.4-7, DOC-A.4.13-2]
      *> accept: {from: 2014}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR5 b: when identifier-1 references a record
      *> description entry that is associated with file-name-1 and not
      *> subordinate to it, the result is "equivalent to the result
      *> that would be obtained if the record description entry were
      *> subordinate to the file description entry referenced by
      *> file-name-1 and the statement WRITE identifier-1 had been
      *> executed." §2023:14.9.51.4 GR7 states it in one sentence for
      *> both cases.
      *> G-R is a record of G, and the SAME RECORD AREA clause gives F
      *> and G one record area. The record written from G-R has its 5
      *> characters, not the 8 of F-R; the last WRITE names F-R itself.
      *> H reads the same physical file and gives the size of each
      *> record in L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5AB60E9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14wf1.dat".
           SELECT G ASSIGN TO "w14wf2.dat".
           SELECT H ASSIGN TO "w14wf1.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  F-R PIC X(8).
       FD  G.
       01  G-R PIC X(5).
       FD  H RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L.
       01  H-R PIC X(8).
       WORKING-STORAGE SECTION.
       01  L PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDEFGH" TO F-R
           MOVE "VWXYZ" TO G-R
           WRITE FILE F FROM G-R
           MOVE "12345678" TO F-R
           WRITE FILE F FROM F-R
           CLOSE F
           OPEN INPUT H
           READ H
               AT END DISPLAY "AT END"
           END-READ
           MOVE L TO L-E
           DISPLAY L-E " " H-R (1:5)
           READ H
               AT END DISPLAY "AT END"
           END-READ
           MOVE L TO L-E
           DISPLAY L-E " " H-R
           CLOSE H
           STOP RUN.
