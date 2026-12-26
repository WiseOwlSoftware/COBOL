      *>--- conformance-case
      *> id: write_keeps_file_position
      *> rules: [GR-9.1.11-p1, GR-9.1.11-p2, GR-14.9.30.4-21]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32, A.3-35, A.3-39]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.1.11 p1 (GR-9.1.11-p1): "The file
      *> position indicator is a conceptual entity that exists for each
      *> file connector that is open in the i-o mode or input mode, and
      *> is used to facilitate exact specification of the record to be
      *> accessed during certain sequences of input-output operations."
      *> Each WRITE is followed by a READ NEXT or PREVIOUS whose record
      *> is the one the indicator designated before the WRITE: after a
      *> START, under an alternate key of reference, and after a DELETE
      *> of the record started at, on indexed and relative files. An
      *> indicator that moved with a WRITE reads another record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPITWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "fpitwo.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               ALTERNATE RECORD KEY IS X-ALT WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT R ASSIGN TO "fpitwor.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-REC.
          05 X-KEY PIC XX.
          05 X-ALT PIC XX.
       FD R.
       01 R-REC PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT X
           MOVE "10CC" TO X-REC WRITE X-REC
           MOVE "30BB" TO X-REC WRITE X-REC
           MOVE "50AA" TO X-REC WRITE X-REC
           CLOSE X
           OPEN I-O X
           MOVE "15" TO X-KEY
           START X KEY IS GREATER THAN X-KEY
           MOVE "20DD" TO X-REC WRITE X-REC
           READ X NEXT
           DISPLAY "A1=" X-REC " " ST
           MOVE "40DD" TO X-REC WRITE X-REC
           READ X NEXT
           DISPLAY "A2=" X-REC " " ST
           READ X PREVIOUS
           DISPLAY "A3=" X-REC " " ST
           MOVE "50AA" TO X-REC REWRITE X-REC
           MOVE "20" TO X-KEY DELETE X RECORD
           READ X NEXT
           DISPLAY "A4=" X-REC " " ST
           MOVE "AA" TO X-ALT
           START X KEY IS EQUAL TO X-ALT
           READ X NEXT
           DISPLAY "B1=" X-REC " " ST
           MOVE "05AB" TO X-REC WRITE X-REC
           READ X NEXT
           DISPLAY "B2=" X-REC " " ST
           MOVE "05" TO X-KEY DELETE X RECORD
           READ X NEXT
           DISPLAY "B3=" X-REC " " ST
           MOVE "30" TO X-KEY
           START X KEY IS EQUAL TO X-KEY
           MOVE "30" TO X-KEY DELETE X RECORD
           READ X NEXT
           DISPLAY "B4=" X-REC " " ST
           CLOSE X
           OPEN OUTPUT R
           MOVE 2 TO RK MOVE "R2" TO R-REC WRITE R-REC
           MOVE 6 TO RK MOVE "R6" TO R-REC WRITE R-REC
           CLOSE R
           OPEN I-O R
           MOVE 3 TO RK
           START R KEY IS GREATER THAN RK
           MOVE 4 TO RK MOVE "R4" TO R-REC WRITE R-REC
           READ R NEXT
           DISPLAY "C1=" R-REC " " ST
           MOVE 1 TO RK MOVE "R1" TO R-REC WRITE R-REC
           READ R PREVIOUS
           DISPLAY "C2=" R-REC " " ST
           CLOSE R
           OPEN I-O R
           READ R NEXT
           DISPLAY "C3=" R-REC " " ST
           CLOSE R
           STOP RUN.
