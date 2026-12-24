      *>--- conformance-case
      *> id: files_9_1_2-p1-2
      *> rules: [GR-9.1.2-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:9.1.2 (Files): the record area of a file is the storage
      *> its records share. The DISPLAY lines of its .out are what that
      *> requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECIOX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "gr912p1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO F1-REC WRITE F1-REC
           MOVE "BRAVO" TO F1-REC WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1 DISPLAY F1-REC " " FS
           MOVE "AXXXX" TO F1-REC
           REWRITE F1-REC DISPLAY FS
           READ F1 DISPLAY F1-REC " " FS
           CLOSE F1
           OPEN INPUT F1
           READ F1 DISPLAY F1-REC
           READ F1 DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
