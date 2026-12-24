      *>--- conformance-case
      *> id: record_key_national_and_source_categories
      *> rules: [SR-12.4.5.12.3-2, 2002-SR-12.3.4.12.2-2,
      *>    2014-SR-12.4.4.11.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.11.2 SR2: "Data-name-1 and data-name-2 shall
      *> reference a data item of category alphanumeric or category
      *> national within a record description entry associated with the
      *> file-name specified in this file control entry."
      *> Three files show the legal keys: NF's data-name-1 is national,
      *> SF's two data-name-2 are national, AF's two are alphanumeric.
      *> A key named by a record-key-name is its data items joined in
      *> the order written, so a random READ finds the record that both
      *> parts name, and a pair with one part of each record finds
      *> none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKCATEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "rkcatn.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS N-KEY.
           SELECT SF ASSIGN TO "rkcats.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS S-KEY SOURCE IS S-HI S-LO.
           SELECT AF ASSIGN TO "rkcata.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS A-KEY SOURCE IS A-HI A-LO.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  N-REC.
           05  N-KEY  PIC N(2).
           05  N-TAG  PIC X(3).
       FD  SF.
       01  S-REC.
           05  S-LO   PIC N.
           05  S-TAG  PIC X(3).
           05  S-HI   PIC N.
       FD  AF.
       01  A-REC.
           05  A-LO   PIC X.
           05  A-TAG  PIC X(3).
           05  A-HI   PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT NF SF AF
           MOVE N"AB" TO N-KEY MOVE "N-1" TO N-TAG
           WRITE N-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE N"CD" TO N-KEY MOVE "N-2" TO N-TAG
           WRITE N-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE N"A" TO S-HI MOVE N"B" TO S-LO
           MOVE "S-1" TO S-TAG
           WRITE S-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE N"C" TO S-HI MOVE N"D" TO S-LO
           MOVE "S-2" TO S-TAG
           WRITE S-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "AA" TO A-HI MOVE "B" TO A-LO
           MOVE "A-1" TO A-TAG
           WRITE A-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           MOVE "CC" TO A-HI MOVE "D" TO A-LO
           MOVE "A-2" TO A-TAG
           WRITE A-REC INVALID KEY DISPLAY "INVALID" END-WRITE
           CLOSE NF SF AF
           OPEN INPUT NF SF AF
           MOVE N"CD" TO N-KEY
           READ NF INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY N-TAG
           END-READ
           MOVE N"A" TO S-HI MOVE N"B" TO S-LO
           READ SF INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY S-TAG
           END-READ
           MOVE N"A" TO S-HI MOVE N"D" TO S-LO
           READ SF INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY S-TAG
           END-READ
           MOVE "CC" TO A-HI MOVE "D" TO A-LO
           READ AF INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY A-TAG
           END-READ
           MOVE "CC" TO A-HI MOVE "B" TO A-LO
           READ AF INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY A-TAG
           END-READ
           CLOSE NF SF AF
           STOP RUN.
