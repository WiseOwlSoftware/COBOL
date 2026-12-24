      *>--- conformance-case
      *> id: pb7032_indexed_external_file_85
      *> rules: [1985-GR-IX.2.4.4-5, 1985-GR-IX.2.5.4-5,
      *>     1985-GR-IX.2.7.4-4]
      *> accept: [85, 2002]
      *> requires: [2002-B.3-16]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.4 GR5, §1985:IX.2.5.4 GR5, §1985:IX.2.7.4 GR4.
      *> An indexed file whose file description entry has the EXTERNAL
      *> clause is one file connector for the whole run unit. The
      *> program and the program it contains each describe it with the
      *> same access mode (DYNAMIC), the same record key at the same
      *> relative location, the same one alternate record key with the
      *> DUPLICATES phrase and the same record description. The
      *> container opens the file and writes three records; the
      *> contained program, which does not open it, starts on the
      *> alternate key, reads the duplicates in the order they were
      *> written (§1985:IX.4.5.4 GR14) and adds a fourth record; the
      *> container then reads on from its own start on the alternate
      *> key and sees that record in its place. The WRITE that creates
      *> a duplicate alternate key value ends with status 02
      *> (§1985:IX.1.3.4 GRL2.1b). Each leg fails if the connector is
      *> not shared, the status is wrong or the order of the duplicates
      *> is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB7032I11X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS E-KEY
               ALTERNATE RECORD KEY IS E-ALT WITH DUPLICATES
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  E-REC.
           05  E-KEY        PIC X(2).
           05  E-ALT        PIC X(2).
           05  E-DATA       PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-ST            PIC XX VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-FILE.
           DISPLAY "OPEN " WS-ST.
           MOVE "01" TO E-KEY.
           MOVE "20" TO E-ALT.
           MOVE "AA" TO E-DATA.
           WRITE E-REC
               INVALID KEY DISPLAY "W1 INVALID".
           MOVE "02" TO E-KEY.
           MOVE "10" TO E-ALT.
           MOVE "BB" TO E-DATA.
           WRITE E-REC
               INVALID KEY DISPLAY "W2 INVALID".
           MOVE "03" TO E-KEY.
           MOVE "20" TO E-ALT.
           MOVE "CC" TO E-DATA.
           WRITE E-REC
               INVALID KEY DISPLAY "W3 INVALID".
           CLOSE EXT-FILE.
           OPEN I-O EXT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CALL "PB7032I12".
           MOVE "10" TO E-ALT.
           START EXT-FILE KEY IS EQUAL TO E-ALT
               INVALID KEY DISPLAY "START INVALID".
           READ EXT-FILE NEXT RECORD
               AT END DISPLAY "EARLY END".
           DISPLAY "C1 " E-KEY " " E-ALT " " E-DATA.
           READ EXT-FILE NEXT RECORD
               AT END DISPLAY "EARLY END".
           DISPLAY "C2 " E-KEY " " E-ALT " " E-DATA.
           READ EXT-FILE NEXT RECORD
               AT END DISPLAY "EARLY END".
           DISPLAY "C3 " E-KEY " " E-ALT " " E-DATA.
           CLOSE EXT-FILE.
           DISPLAY "CLOSE " WS-ST.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB7032I11X"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS E-KEY
               ALTERNATE RECORD KEY IS E-ALT WITH DUPLICATES
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  E-REC.
           05  E-KEY        PIC X(2).
           05  E-ALT        PIC X(2).
           05  E-DATA       PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-ST2           PIC XX VALUE "00".
       PROCEDURE DIVISION.
       INNER-PARA.
           MOVE "20" TO E-ALT.
           START EXT-FILE KEY IS EQUAL TO E-ALT
               INVALID KEY DISPLAY "I START INVALID".
           DISPLAY "I START " WS-ST2.
           READ EXT-FILE NEXT RECORD
               AT END DISPLAY "I EARLY END".
           DISPLAY "I1 " E-KEY " " E-ALT " " E-DATA.
           READ EXT-FILE NEXT RECORD
               AT END DISPLAY "I EARLY END".
           DISPLAY "I2 " E-KEY " " E-ALT " " E-DATA.
           MOVE "04" TO E-KEY.
           MOVE "10" TO E-ALT.
           MOVE "DD" TO E-DATA.
           WRITE E-REC
               INVALID KEY DISPLAY "I W INVALID".
           DISPLAY "I WRITE " WS-ST2.
           EXIT PROGRAM.
       END PROGRAM PB7032I12.
       END PROGRAM PB7032I11.
