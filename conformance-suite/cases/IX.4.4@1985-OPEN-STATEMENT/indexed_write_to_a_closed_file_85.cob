      *>--- conformance-case
      *> id: indexed_write_to_a_closed_file_85
      *> rules: [1985-GR-IX.4.4.4-3, 1985-GR-IX.4.9.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR3: "When a file is not in an open mode, no
      *> statement may be executed which references the file, either
      *> explicitly or implicitly". The WRITE statement names the
      *> record, so it references the file implicitly. The file was
      *> closed: the WRITE is unsuccessful with I-O status 48
      *> (§1985:IX.1.3.4). The first WRITE, of the open file, gives
      *> 00. The USE procedure shows 48 and ends the run unit, so what
      *> the implementor does after a critical status decides nothing.
      *> Fails if the WRITE is carried out or gives another status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXWRCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "IDXWRCL.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS F-REC
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "INVALID KEY 1".
           DISPLAY "WRITE " ST.
           CLOSE F.
           WRITE F-REC INVALID KEY DISPLAY "INVALID KEY 2".
           STOP RUN.
