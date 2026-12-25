      *>--- conformance-case
      *> id: pb7032_relative_fd_record_forms_85
      *> rules: [1985-SR-VIII.3.2.3-1, 1985-SR-VIII.3.2.3-3,
      *>    1985-FMT-VIII.2.3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.3.2.2 and §1985:VIII.3.2.3 SR1, SR3: the level
      *> indicator FD precedes each file-name and each file description
      *> entry is followed by its record description entries. Five
      *> relative files carry the forms of the entry's clauses with
      *> their optional words left out: BLOCK without CONTAINS and
      *> CHARACTERS, RECORD without CONTAINS and CHARACTERS (format 1
      *> of the RECORD clause, §1985:VII.3.8.2), RECORD VARYING without
      *> IS, IN, SIZE and ON (format 2), RECORD IS VARYING IN SIZE
      *> without FROM, or with FROM alone, and RECORD with a minimum and
      *> a maximum (format 3), the sizes of the smallest and the largest
      *> record (§1985:VII.3.8.4 GR14); LABEL RECORD and DATA RECORD without IS,
      *> LABEL RECORDS and DATA RECORDS without ARE. A record written
      *> to each file reads back whole. Where DEPENDING names an item
      *> the program places the record length there before WRITE
      *> (§1985:VII.3.8.4 GR8) and the READ puts the length of the
      *> record just read there (§1985:VII.3.8.4 GR11): 7 and 9. Each
      *> leg fails if a clause form is refused or a record is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "PB7032R4A" ORGANIZATION IS RELATIVE.
           SELECT F-B ASSIGN TO "PB7032R4B" ORGANIZATION IS RELATIVE.
           SELECT F-C ASSIGN TO "PB7032R4C" ORGANIZATION IS RELATIVE.
           SELECT F-D ASSIGN TO "PB7032R4D" ORGANIZATION IS RELATIVE.
           SELECT F-E ASSIGN TO "PB7032R4E" ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F-A
           BLOCK 5 RECORDS
           RECORD 10
           LABEL RECORD STANDARD
           DATA RECORD A-REC.
       01  A-REC            PIC X(10).
       FD  F-B
           RECORD VARYING FROM 5 TO 10 CHARACTERS DEPENDING WS-LB
           LABEL RECORDS STANDARD
           DATA RECORDS B-REC.
       01  B-REC            PIC X(10).
       FD  F-C
           BLOCK 20
           RECORD IS VARYING IN SIZE 5 TO 10 CHARACTERS
               DEPENDING ON WS-LC.
       01  C-REC            PIC X(10).
       FD  F-D
           RECORD IS VARYING IN SIZE FROM 5 CHARACTERS.
       01  D-REC            PIC X(10).
       FD  F-E
           RECORD 5 TO 10.
       01  E-REC            PIC X(5).
       01  E-LONG           PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LB            PIC 9(2).
       01  WS-LC            PIC 9(2).
       01  WS-SHOW          PIC Z9.
       01  WS-IN            PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-A.
           MOVE "AAAAAAAAAA" TO A-REC.
           WRITE A-REC INVALID KEY DISPLAY "A INVALID".
           CLOSE F-A.
           OPEN INPUT F-A.
           READ F-A INTO WS-IN AT END DISPLAY "A EARLY END".
           DISPLAY "FA " WS-IN.
           CLOSE F-A.
           OPEN OUTPUT F-B.
           MOVE "BBBBBBBBBB" TO B-REC.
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
           MOVE "CCCCCCCCCC" TO C-REC.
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
           MOVE "DDDDDDDDDD" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "D INVALID".
           CLOSE F-D.
           OPEN INPUT F-D.
           READ F-D INTO WS-IN AT END DISPLAY "D EARLY END".
           DISPLAY "FD " WS-IN.
           CLOSE F-D.
           OPEN OUTPUT F-E.
           MOVE "EEEEE" TO E-REC.
           WRITE E-REC INVALID KEY DISPLAY "E INVALID".
           MOVE "EEEEEEEEEE" TO E-LONG.
           WRITE E-LONG INVALID KEY DISPLAY "E INVALID".
           CLOSE F-E.
           OPEN INPUT F-E.
           READ F-E AT END DISPLAY "E EARLY END".
           DISPLAY "FE " E-REC.
           READ F-E INTO WS-IN AT END DISPLAY "E EARLY END".
           DISPLAY "FE " WS-IN.
           CLOSE F-E.
           STOP RUN.
