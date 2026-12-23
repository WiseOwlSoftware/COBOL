      *>--- conformance-case
      *> id: 2014-DOC-A_1-127-keyed-entry
      *> rules: [2014-DOC-A.1-127]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> 2014-DOC-A.1-127 (A.1 item 146 of 2023): a relative record is a
      *> leaf entry of 6 + 8 + 4 + size bytes, an indexed record with one
      *> key of 8 bytes one of 6 + 8 + 4 + 8 + size bytes; a leaf holds
      *> 4,064 / entry of them. Records of 998 and 999 (relative) and of
      *> 990 and 991 (indexed) give entries of 1,016 and 1,017 bytes: 4
      *> and 3 to a leaf, so 60 records in key order take 15 and 20
      *> leaves. The second file is 5 pages of 4,096 bytes longer. One
      *> byte more or less in an entry gives 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A127K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "d14kra"
               ORGANIZATION IS RELATIVE.
           SELECT RA-P ASSIGN TO "d14kra"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RB ASSIGN TO "d14krb"
               ORGANIZATION IS RELATIVE.
           SELECT RB-P ASSIGN TO "d14krb"
               ORGANIZATION IS SEQUENTIAL.
           SELECT XA ASSIGN TO "d14kxa"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XA-K.
           SELECT XA-P ASSIGN TO "d14kxa"
               ORGANIZATION IS SEQUENTIAL.
           SELECT XB ASSIGN TO "d14kxb"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XB-K.
           SELECT XB-P ASSIGN TO "d14kxb"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RA.
       01 RA-R.
          05 RA-K PIC X(8).
          05 FILLER PIC X(990).
       FD RA-P.
       01 RA-PR PIC X(4096).
       FD RB.
       01 RB-R.
          05 RB-K PIC X(8).
          05 FILLER PIC X(991).
       FD RB-P.
       01 RB-PR PIC X(4096).
       FD XA.
       01 XA-R.
          05 XA-K PIC X(8).
          05 FILLER PIC X(982).
       FD XA-P.
       01 XA-PR PIC X(4096).
       FD XB.
       01 XB-R.
          05 XB-K PIC X(8).
          05 FILLER PIC X(983).
       FD XB-P.
       01 XB-PR PIC X(4096).
       WORKING-STORAGE SECTION.
       01 I PIC 9(8).
       01 E PIC X.
       01 P PIC S9(5).
       01 PE PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RA
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 60
               MOVE SPACES TO RA-R
               MOVE I TO RA-K
               WRITE RA-R
           END-PERFORM
           CLOSE RA
           OPEN OUTPUT RB
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 60
               MOVE SPACES TO RB-R
               MOVE I TO RB-K
               WRITE RB-R
           END-PERFORM
           CLOSE RB
           OPEN OUTPUT XA
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 60
               MOVE SPACES TO XA-R
               MOVE I TO XA-K
               WRITE XA-R
           END-PERFORM
           CLOSE XA
           OPEN OUTPUT XB
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 60
               MOVE SPACES TO XB-R
               MOVE I TO XB-K
               WRITE XB-R
           END-PERFORM
           CLOSE XB
           MOVE 0 TO P
           MOVE "N" TO E
           OPEN INPUT RA-P
           PERFORM UNTIL E = "Y"
               READ RA-P AT END MOVE "Y" TO E
                   NOT AT END SUBTRACT 1 FROM P
               END-READ
           END-PERFORM
           CLOSE RA-P
           MOVE "N" TO E
           OPEN INPUT RB-P
           PERFORM UNTIL E = "Y"
               READ RB-P AT END MOVE "Y" TO E
                   NOT AT END ADD 1 TO P
               END-READ
           END-PERFORM
           CLOSE RB-P
           MOVE P TO PE
           DISPLAY "RELATIVE " PE
           MOVE 0 TO P
           MOVE "N" TO E
           OPEN INPUT XA-P
           PERFORM UNTIL E = "Y"
               READ XA-P AT END MOVE "Y" TO E
                   NOT AT END SUBTRACT 1 FROM P
               END-READ
           END-PERFORM
           CLOSE XA-P
           MOVE "N" TO E
           OPEN INPUT XB-P
           PERFORM UNTIL E = "Y"
               READ XB-P AT END MOVE "Y" TO E
                   NOT AT END ADD 1 TO P
               END-READ
           END-PERFORM
           CLOSE XB-P
           MOVE P TO PE
           DISPLAY "INDEXED  " PE
           STOP RUN.
