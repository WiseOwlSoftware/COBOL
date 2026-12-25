      *>--- conformance-case
      *> id: pb5924-logical-records-in-blocks-85
      *> rules: [1985-GR-IV.4.3.1.2-p4, 1985-GR-IV.4.3.1-p1,
      *>    1985-GR-IV.4.3.1.1-p1, 1985-GR-IV.4.3.1.2-p1,
      *>    1985-GR-IV.4.3.1.2-p2, 1985-GR-IV.4.3.1.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.1.2: "A logical record may be contained within a
      *> single physical unit; or several logical records may be
      *> contained within a single physical unit; or a logical record
      *> may require more than one physical unit to contain it."
      *> BLK-FILE has three records in a block, and the last block is
      *> partial; ONE-FILE has one. A block of SPAN-FILE has 4
      *> characters and its record 10, so a record extends across
      *> physical records, as §1985:VII.3.3.3 GR2a allows. Every record
      *> is read back whole and in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BLK-FILE ASSIGN TO BLKDISK
               ORGANIZATION IS SEQUENTIAL.
           SELECT ONE-FILE ASSIGN TO ONEDISK
               ORGANIZATION IS SEQUENTIAL.
           SELECT SPAN-FILE ASSIGN TO SPNDISK
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BLK-FILE
           BLOCK CONTAINS 3 RECORDS
           RECORD CONTAINS 4 CHARACTERS
           LABEL RECORDS ARE STANDARD.
       01  BLK-REC.
           05  R-TAG         PIC XXX.
           05  R-NUM         PIC 9.
       FD  ONE-FILE
           BLOCK CONTAINS 1 RECORDS
           LABEL RECORDS ARE STANDARD.
       01  ONE-REC           PIC X(4).
       FD  SPAN-FILE
           BLOCK CONTAINS 4 CHARACTERS
           LABEL RECORDS ARE STANDARD.
       01  SPAN-REC          PIC X(10).
       WORKING-STORAGE SECTION.
       01  I                 PIC 9 VALUE 0.
       01  EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT BLK-FILE.
           PERFORM 7 TIMES
               ADD 1 TO I
               MOVE "REC" TO R-TAG
               MOVE I TO R-NUM
               WRITE BLK-REC
           END-PERFORM.
           CLOSE BLK-FILE.
           OPEN INPUT BLK-FILE.
           PERFORM UNTIL EOF = "Y"
               READ BLK-FILE
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY BLK-REC
               END-READ
           END-PERFORM.
           CLOSE BLK-FILE.
           OPEN OUTPUT ONE-FILE SPAN-FILE.
           MOVE "ONE1" TO ONE-REC.
           WRITE ONE-REC.
           MOVE "ONE2" TO ONE-REC.
           WRITE ONE-REC.
           MOVE "ABCDEFGHIJ" TO SPAN-REC.
           WRITE SPAN-REC.
           MOVE "KLMNOPQRST" TO SPAN-REC.
           WRITE SPAN-REC.
           CLOSE ONE-FILE SPAN-FILE.
           OPEN INPUT ONE-FILE SPAN-FILE.
           PERFORM 2 TIMES
               READ ONE-FILE
                   AT END DISPLAY "ONE-FILE ENDS"
                   NOT AT END DISPLAY ONE-REC
               END-READ
           END-PERFORM.
           PERFORM 2 TIMES
               READ SPAN-FILE
                   AT END DISPLAY "SPAN-FILE ENDS"
                   NOT AT END DISPLAY SPAN-REC
               END-READ
           END-PERFORM.
           CLOSE ONE-FILE SPAN-FILE.
           STOP RUN.
