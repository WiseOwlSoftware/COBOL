      *>--- conformance-case
      *> id: start_leftmost_item_of_the_alternate_key
      *> rules: [GR-14.9.41.4-16, SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Fails if a START on an item that begins the alternate key
      *> leaves the prime key as the key of reference.
      *> §2023:14.9.41.4 GR16: the key "that shares a leftmost character
      *> with the data item specified in the KEY phrase, becomes the key
      *> of reference", and it "is used for subsequent sequential READ
      *> statements".
      *> A1 begins the alternate key A. In the order of A the records
      *> are 411 (11), 221 (21), 331 (31) and 139 (39); the START is at
      *> 221. In the order of K the record 411 would come last and 139
      *> not at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLFTALT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "stlftalt.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS A.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X.
          05 A.
             10 A1 PIC X.
             10 A2 PIC X.
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           MOVE "139" TO R
           WRITE R
           MOVE "221" TO R
           WRITE R
           MOVE "331" TO R
           WRITE R
           MOVE "411" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE "2" TO A1
           START F KEY IS EQUAL TO A1
               INVALID KEY DISPLAY "INVALID"
           END-START
           PERFORM UNTIL E = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY R
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
