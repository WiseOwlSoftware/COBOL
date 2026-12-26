      *>--- conformance-case
      *> id: indexed-record-truncated-to-its-description-85
      *> rules: [1985-GR-IX.4.5.4-18]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR18: "If the number of character positions in
      *> the record that is read is greater than the maximum size
      *> specified by the record description entries for file-name-1,
      *> the record is truncated on the right to the maximum size. In
      *> either of these cases, the READ statement is successful".
      *> The file holds records of 30 and of 3 characters. Both file
      *> descriptions have the same RECORD clause, 3 to 100, so no file
      *> attribute conflicts; the one record description of RDF has 10
      *> characters. A READ of the long record gives its first 10, one
      *> of the short record its 3, whose other positions are
      *> undefined and not displayed. The first digit of the I-O
      *> status, 0, is that of a successful completion.
      *> Both records are read in sequence, then at random by key.
      *> Fails if the READ of the long record is unsuccessful, or
      *> leaves the record area unfilled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTRC85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "idxtrc85.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS W-KEY
               FILE STATUS IS ST.
           SELECT RDF ASSIGN TO "idxtrc85.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  WF RECORD IS VARYING IN SIZE FROM 3 TO 100 CHARACTERS.
       01  W3.
           05  W-KEY PIC XX.
           05  FILLER PIC X.
       01  W30 PIC X(30).
       FD  RDF RECORD IS VARYING IN SIZE FROM 3 TO 100 CHARACTERS.
       01  R10.
           05  R-KEY PIC XX.
           05  FILLER PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF.
           MOVE "01CDEFGHIJKLMNOPQRSTUVWXYZ1234" TO W30.
           WRITE W30 INVALID KEY DISPLAY "INVALID KEY".
           MOVE "02Z" TO W3.
           WRITE W3 INVALID KEY DISPLAY "INVALID KEY".
           CLOSE WF.
           OPEN INPUT RDF.
           READ RDF NEXT RECORD AT END DISPLAY "AT END".
           DISPLAY "NEXT LONG    " ST (1:1) " " R10.
           READ RDF NEXT RECORD AT END DISPLAY "AT END".
           DISPLAY "NEXT SHORT   " ST (1:1) " " R10 (1:3).
           MOVE "01" TO R-KEY.
           READ RDF INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY "RANDOM LONG  " ST (1:1) " " R10.
           MOVE "02" TO R-KEY.
           READ RDF INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY "RANDOM SHORT " ST (1:1) " " R10 (1:3).
           CLOSE RDF.
           STOP RUN.
