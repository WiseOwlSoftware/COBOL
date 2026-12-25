      *>--- conformance-case
      *> id: record_varying_maximum_above_the_record
      *> rules: [2002-GR-13.16.41.3-7,
      *>    2014-GR-13.18.43.3-7, 2014-GR-13.18.43.3-9,
      *>    2002-GR-13.16.41.3-9, 2014-GR-13.18.43.3-10,
      *>    2002-GR-13.16.41.3-10]
      *> accept: [2002, 2014]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:13.16.41.3 GR7 (§2014:13.18.43.3 GR7): "Integer-2
      *> specifies the minimum number of bytes to be contained in any
      *> record of the file. Integer-3 specifies the maximum number of
      *> bytes in any record of the file." The record description has 4
      *> bytes and integer-3 is 8, so the clause, not the description,
      *> gives the maximum: a record of 8 bytes is written (00) and its
      *> length read back is 8. A record of 9 bytes is too long: I-O
      *> status 44, shown by the USE procedure, which ends the run
      *> unit. A compiler that takes the maximum from the description
      *> refuses the record of 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECMAX8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "recmax8.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  VF RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON VL.
       01  VR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  VL PIC 99.
       01  VL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON VF.
       D1-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT VF
           MOVE "ABCD" TO VR
           MOVE 3 TO VL
           WRITE VR
           DISPLAY "WRITE OF 3 " FS
           MOVE "ABCD" TO VR
           MOVE 8 TO VL
           WRITE VR
           DISPLAY "WRITE OF 8 " FS
           CLOSE VF
           OPEN INPUT VF
           MOVE 0 TO VL
           READ VF
           MOVE VL TO VL-E
           DISPLAY "READ " FS " LENGTH " VL-E " " VR (1:3)
           MOVE 0 TO VL
           READ VF
           MOVE VL TO VL-E
           DISPLAY "READ " FS " LENGTH " VL-E " " VR
           CLOSE VF
           OPEN EXTEND VF
           MOVE "ABCD" TO VR
           MOVE 9 TO VL
           WRITE VR
           DISPLAY "NOT REACHED"
           STOP RUN.
