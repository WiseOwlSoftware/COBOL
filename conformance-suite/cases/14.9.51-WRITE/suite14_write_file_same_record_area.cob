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
      *> F-S is a second record of F: the statement that names it writes
      *> its 3 characters, a compiler that takes the first or the
      *> longest record of the file 8. RLF is a relative file with two
      *> records too, and the shorter one is written first; RLH reads it
      *> and gives the size in M.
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
           SELECT RLF ASSIGN TO "w14wf3.dat"
               ORGANIZATION IS RELATIVE.
           SELECT RLH ASSIGN TO "w14wf3.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  F-R PIC X(8).
       01  F-S PIC X(3).
       FD  G.
       01  G-R PIC X(5).
       FD  H RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L.
       01  H-R PIC X(8).
       FD  RLF RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  RF-R PIC X(8).
       01  RF-S PIC X(3).
       FD  RLH RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON M.
       01  RH-R PIC X(8).
       WORKING-STORAGE SECTION.
       01  L PIC 99.
       01  M PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCDEFGH" TO F-R
           MOVE "VWXYZ" TO G-R
           WRITE FILE F FROM G-R
           MOVE "12345678" TO F-R
           WRITE FILE F FROM F-R
           MOVE "QRS" TO F-S
           WRITE FILE F FROM F-S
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
           READ H
               AT END DISPLAY "AT END"
           END-READ
           MOVE L TO L-E
           DISPLAY L-E " " H-R (1:3)
           CLOSE H
           OPEN OUTPUT RLF
           MOVE "abcdefgh" TO RF-R
           MOVE "xyz" TO RF-S
           WRITE FILE RLF FROM RF-S
           MOVE "ijklmnop" TO RF-R
           WRITE FILE RLF FROM RF-R
           CLOSE RLF
           OPEN INPUT RLH
           READ RLH
               AT END DISPLAY "AT END"
           END-READ
           MOVE M TO L-E
           DISPLAY "RELATIVE " L-E " " RH-R (1:3)
           READ RLH
               AT END DISPLAY "AT END"
           END-READ
           MOVE M TO L-E
           DISPLAY "RELATIVE " L-E " " RH-R
           CLOSE RLH
           STOP RUN.
