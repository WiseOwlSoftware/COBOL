       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT STOCK ASSIGN TO "stock.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-PART
               ALTERNATE RECORD KEY IS S-BIN WITH DUPLICATES
               FILE STATUS IS S-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD STOCK.
       01 STOCK-REC.
          05 S-PART PIC X(4).
          05 S-BIN  PIC X(2).
          05 S-QTY  PIC 9(3).
       WORKING-STORAGE SECTION.
       01 S-STATUS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT STOCK
           MOVE "B200A1005" TO STOCK-REC
           WRITE STOCK-REC
           MOVE "A100A1007" TO STOCK-REC
           WRITE STOCK-REC
           DISPLAY "duplicate alternate: " S-STATUS
           WRITE STOCK-REC
           DISPLAY "duplicate prime: " S-STATUS
           CLOSE STOCK
           OPEN INPUT STOCK
           MOVE "A1" TO S-BIN
           START STOCK KEY IS EQUAL TO S-BIN
           READ STOCK NEXT
           DISPLAY "first of bin A1: " S-PART " " S-STATUS
           CLOSE STOCK
           STOP RUN.
