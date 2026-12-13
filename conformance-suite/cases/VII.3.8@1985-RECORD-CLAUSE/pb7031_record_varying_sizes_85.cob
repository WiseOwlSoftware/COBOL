      *>--- conformance-case
      *> id: pb7031_record_varying_sizes_85
      *> rules: [1985-GR-VII.3.8.4-4, 1985-GR-VII.3.8.4-15,
      *>     1985-SR-VII.3.8.3-2, 1985-SR-VII.3.8.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR4, GR15, §1985:VII.3.8.3 SR2, SR3 (THE
      *> RECORD CLAUSE, format 2). RECORD IS VARYING IN SIZE FROM 3 TO
      *> 8 CHARACTERS: integer-3 (8) is greater than integer-2 (3)
      *> (SR3), integer-2 is the minimum and integer-3 the maximum size
      *> of any record (GR4). No record description is smaller than 3 or
      *> larger than 8 (SR2): REC-A is 3 positions, and REC-B is 2 fixed
      *> positions plus a table of 1 to 6 one-position elements, which
      *> GR15 sizes as the fixed part plus the maximum of the variable
      *> part: 2 + 6 = 8. The record length goes to REC-LEN before each
      *> WRITE (§1985:VII.3.8.4 GR8) and READ sets REC-LEN to the size
      *> of the record read (GR11). Three records of 3, 8 and 5
      *> positions are written and read, and each record is shown
      *> through REC-LEN positions of REC-C. Expected: each length and
      *> each record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb7031f.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON REC-LEN.
       01  REC-A PIC X(3).
       01  REC-C PIC X(8).
       01  REC-B.
           05  B-HEAD PIC X(2).
           05  B-ITEM PIC X OCCURS 1 TO 6 TIMES DEPENDING ON B-N.
       WORKING-STORAGE SECTION.
       01  REC-LEN PIC 9.
       01  B-N PIC 9.
       01  LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VF.
           MOVE 3 TO REC-LEN.
           MOVE "ABC" TO REC-A.
           WRITE REC-A.
           MOVE 6 TO B-N.
           MOVE 8 TO REC-LEN.
           MOVE "HD" TO B-HEAD.
           MOVE "1" TO B-ITEM (1).
           MOVE "2" TO B-ITEM (2).
           MOVE "3" TO B-ITEM (3).
           MOVE "4" TO B-ITEM (4).
           MOVE "5" TO B-ITEM (5).
           MOVE "6" TO B-ITEM (6).
           WRITE REC-B.
           MOVE 3 TO B-N.
           MOVE 5 TO REC-LEN.
           MOVE "XY" TO B-HEAD.
           MOVE "7" TO B-ITEM (1).
           MOVE "8" TO B-ITEM (2).
           MOVE "9" TO B-ITEM (3).
           WRITE REC-B.
           CLOSE VF.
           OPEN INPUT VF.
           PERFORM 3 TIMES
               READ VF
                   AT END DISPLAY "VF EMPTY"
               END-READ
               MOVE REC-LEN TO LEN-E
               DISPLAY "LEN " LEN-E " DATA " REC-C (1:REC-LEN)
           END-PERFORM.
           CLOSE VF.
           STOP RUN.
