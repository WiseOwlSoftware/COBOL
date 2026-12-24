      *>--- conformance-case
      *> id: suite14_record_area_extend_unsuccessful_write
      *> rules: [GR-9.1.2-p1, 2014-GR-9.1.2-p1, 2002-GR-9.1.2-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §2014:9.1.2 p1: "For files open in the extend or output mode,
      *> the logical record is available until execution of a successful
      *> write or rewrite."
      *> The file is open in the extend mode, and the key of the record
      *> is lower than the last key in the file, so the WRITE is
      *> unsuccessful with I-O status 21. The record is still in the
      *> record area, and with another key it is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WU7KIJ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WU7KIJ.dat"
               ORGANIZATION INDEXED ACCESS SEQUENTIAL
               RECORD KEY F1-KEY FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC.
          05 F1-KEY PIC X.
          05 F1-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "B" TO F1-KEY
           MOVE "FIRST" TO F1-DATA
           WRITE F1-REC
           CLOSE F1
           OPEN EXTEND F1
           MOVE "A" TO F1-KEY
           MOVE "KEPT " TO F1-DATA
           WRITE F1-REC
           DISPLAY FS
           DISPLAY F1-KEY
           DISPLAY F1-DATA
           MOVE "C" TO F1-KEY
           WRITE F1-REC
           DISPLAY FS
           CLOSE F1
           OPEN INPUT F1
           READ F1 NEXT
           READ F1 NEXT
           DISPLAY F1-KEY
           DISPLAY F1-DATA
           CLOSE F1
           STOP RUN.
