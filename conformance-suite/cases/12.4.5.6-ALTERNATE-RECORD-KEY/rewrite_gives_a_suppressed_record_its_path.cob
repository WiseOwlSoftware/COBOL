      *>--- conformance-case
      *> id: rewrite_gives_a_suppressed_record_its_path
      *> rules: [GR-12.4.5.6.4-6]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.4 GR6: "Literal-1 establishes the key
      *> suppression value for this alternate record key for WRITE and
      *> REWRITE statements." The access path is not provided "when the
      *> value of data-name-1 or record-key-name-1 in that record is
      *> equal to literal-1". The record is written with the
      *> suppression value, so no path leads to it. REWRITE then gives
      *> its key the value "BB", which is not equal to the literal:
      *> READ by the alternate key finds the record. Fails if REWRITE
      *> takes paths away only, and gives none to a record that had
      *> none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPRWOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SUPRWOUT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               ALTERNATE RECORD KEY IS F-ALT SUPPRESS WHEN "XX"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-KEY PIC X.
           05 F-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "1" TO F-KEY
           MOVE "XX" TO F-ALT
           WRITE F-REC INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE F
           OPEN I-O F
           MOVE "XX" TO F-ALT
           READ F KEY IS F-ALT
               INVALID KEY DISPLAY "BEFORE " ST
               NOT INVALID KEY DISPLAY "BEFORE RECORD " F-KEY
           END-READ
           MOVE "1" TO F-KEY
           MOVE "BB" TO F-ALT
           REWRITE F-REC INVALID KEY DISPLAY "NOT REWRITTEN"
           END-REWRITE
           MOVE "9" TO F-KEY
           MOVE "BB" TO F-ALT
           READ F KEY IS F-ALT
               INVALID KEY DISPLAY "AFTER " ST
               NOT INVALID KEY DISPLAY "AFTER RECORD " F-KEY
           END-READ
           CLOSE F
           STOP RUN.
