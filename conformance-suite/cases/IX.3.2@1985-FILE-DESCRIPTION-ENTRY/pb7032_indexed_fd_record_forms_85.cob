      *>--- conformance-case
      *> id: pb7032_indexed_fd_record_forms_85
      *> rules: [1985-SR-IX.3.2.3-1, 1985-SR-IX.3.2.3-3,
      *>     1985-FMT-IX.3.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.3.2.2 and §1985:IX.3.2.3 SR1, SR3: the level indicator
      *> FD precedes each file-name and each file description entry is
      *> followed by its record description entries. Five indexed
      *> files carry the forms of the entry's clauses with their
      *> optional words left out: BLOCK without CONTAINS and
      *> CHARACTERS, RECORD without CONTAINS and CHARACTERS (format 1
      *> of the RECORD clause, §1985:VII.3.8.2), RECORD VARYING without
      *> IS, IN, SIZE and ON (format 2), RECORD IS VARYING IN SIZE
      *> without FROM, or with FROM alone, and RECORD with a minimum and
      *> a maximum (format 3); LABEL RECORD and DATA RECORD without IS,
      *> LABEL RECORDS and DATA RECORDS without ARE. The prime key is
      *> within the first x character positions of a variable length
      *> record, x being its minimum size (§1985:IX.2.7.3 SR4). A record
      *> written to each file reads back whole. Where DEPENDING names
      *> an item the program places the record length there before WRITE
      *> (§1985:VII.3.8.4 GR8) and the READ puts the length of the
      *> record just read there (§1985:VII.3.8.4 GR11): 7 and 9, the
      *> records read being the first 7 and 9 characters written. Each
      *> leg fails if a clause form is refused or a record is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "PB7032I6A" ORGANIZATION IS INDEXED
               RECORD KEY IS A-KEY.
           SELECT F-B ASSIGN TO "PB7032I6B" ORGANIZATION IS INDEXED
               RECORD KEY IS B-KEY.
           SELECT F-C ASSIGN TO "PB7032I6C" ORGANIZATION IS INDEXED
               RECORD KEY IS C-KEY.
           SELECT F-D ASSIGN TO "PB7032I6D" ORGANIZATION IS INDEXED
               RECORD KEY IS D-KEY.
           SELECT F-E ASSIGN TO "PB7032I6E" ORGANIZATION IS INDEXED
               RECORD KEY IS E-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  F-A
           BLOCK 5 RECORDS
           RECORD 10
           LABEL RECORD STANDARD
           DATA RECORD A-REC.
       01  A-REC.
           05  A-KEY        PIC X(2).
           05  A-DATA       PIC X(8).
       FD  F-B
           RECORD VARYING FROM 5 TO 10 CHARACTERS DEPENDING WS-LB
           LABEL RECORDS STANDARD
           DATA RECORDS B-REC.
       01  B-REC.
           05  B-KEY        PIC X(2).
           05  B-DATA       PIC X(8).
       FD  F-C
           BLOCK 20
           RECORD IS VARYING IN SIZE 5 TO 10 CHARACTERS
               DEPENDING ON WS-LC.
       01  C-REC.
           05  C-KEY        PIC X(2).
           05  C-DATA       PIC X(8).
       FD  F-D
           RECORD IS VARYING IN SIZE FROM 5 CHARACTERS.
       01  D-REC.
           05  D-KEY        PIC X(2).
           05  D-DATA       PIC X(8).
       FD  F-E
           RECORD 5 TO 10.
       01  E-REC.
           05  E-KEY        PIC X(2).
           05  E-DATA       PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-LB            PIC 9(2).
       01  WS-LC            PIC 9(2).
       01  WS-SHOW          PIC Z9.
       01  WS-IN            PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-A.
           MOVE "A1AAAAAAAA" TO A-REC.
           WRITE A-REC INVALID KEY DISPLAY "A INVALID".
           CLOSE F-A.
           OPEN INPUT F-A.
           READ F-A INTO WS-IN AT END DISPLAY "A EARLY END".
           DISPLAY "FA " WS-IN.
           CLOSE F-A.
           OPEN OUTPUT F-B.
           MOVE "B1BBBBBBBB" TO B-REC.
           MOVE 7 TO WS-LB.
           WRITE B-REC INVALID KEY DISPLAY "B INVALID".
           CLOSE F-B.
           OPEN INPUT F-B.
           MOVE 0 TO WS-LB.
           READ F-B INTO WS-IN AT END DISPLAY "B EARLY END".
           MOVE WS-LB TO WS-SHOW.
           DISPLAY "FB" WS-SHOW " " WS-IN.
           CLOSE F-B.
           OPEN OUTPUT F-C.
           MOVE "C1CCCCCCCC" TO C-REC.
           MOVE 9 TO WS-LC.
           WRITE C-REC INVALID KEY DISPLAY "C INVALID".
           CLOSE F-C.
           OPEN INPUT F-C.
           MOVE 0 TO WS-LC.
           READ F-C INTO WS-IN AT END DISPLAY "C EARLY END".
           MOVE WS-LC TO WS-SHOW.
           DISPLAY "FC" WS-SHOW " " WS-IN.
           CLOSE F-C.
           OPEN OUTPUT F-D.
           MOVE "D1DDDDDDDD" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "D INVALID".
           CLOSE F-D.
           OPEN INPUT F-D.
           READ F-D INTO WS-IN AT END DISPLAY "D EARLY END".
           DISPLAY "FD " WS-IN.
           CLOSE F-D.
           OPEN OUTPUT F-E.
           MOVE "E1EEEEEE" TO E-REC.
           WRITE E-REC INVALID KEY DISPLAY "E INVALID".
           CLOSE F-E.
           OPEN INPUT F-E.
           READ F-E INTO WS-IN AT END DISPLAY "E EARLY END".
           DISPLAY "FE " WS-IN.
           CLOSE F-E.
           STOP RUN.
