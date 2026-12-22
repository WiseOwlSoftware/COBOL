      *>--- conformance-case
      *> id: files_9_1_2-p1
      *> rules: [GR-9.1.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.2 (Files): the record area is the storage from which
      *> and into which logical records are transferred. The DISPLAY
      *> lines of its .out are what that requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECAREAX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECAREAX3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC
           WRITE F1-REC
           MOVE "BRAVO" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
