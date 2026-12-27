       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEDGER.
      *> The program of the release's proof: a sequential file written and
      *> read back, a CALL of a program compiled apart from this one, and
      *> a report. 19.99 * 1.08 is 21.5892, and COMPUTE without ROUNDED
      *> truncates it to 21.58, so the total is 400.12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ADDTAX.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LEDGER-FILE ASSIGN TO "ledger.dat"
               FILE STATUS IS LEDGER-STATUS.
           SELECT PRINT-FILE ASSIGN TO "ledger.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LEDGER-FILE.
       01  LEDGER-RECORD.
           05 ITEM-NAME   PIC X(8).
           05 AMOUNT      PIC 9(5)V99.
       FD  PRINT-FILE REPORT IS TAX-REPORT.
       WORKING-STORAGE SECTION.
       01  LEDGER-STATUS  PIC XX.
       01  RATE           PIC 9V99 VALUE 0.08.
       01  TOTAL          PIC 9(6)V99.
       01  AT-END-SWITCH  PIC X VALUE "N".
           88 NO-MORE     VALUE "Y".
       REPORT SECTION.
       RD  TAX-REPORT CONTROL IS FINAL.
       01  ITEM-LINE TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1    PIC X(8) SOURCE ITEM-NAME.
           05 COLUMN 10   PIC ZZZ,ZZ9.99 SOURCE TOTAL.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 COLUMN 1    PIC X(8) VALUE "TOTAL".
           05 COLUMN 10   PIC ZZZ,ZZ9.99 SUM TOTAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LEDGER-FILE
           MOVE "PAPER" TO ITEM-NAME
           MOVE 100.00 TO AMOUNT
           WRITE LEDGER-RECORD
           MOVE "INK" TO ITEM-NAME
           MOVE 250.50 TO AMOUNT
           WRITE LEDGER-RECORD
           MOVE "TAPE" TO ITEM-NAME
           MOVE 19.99 TO AMOUNT
           WRITE LEDGER-RECORD
           CLOSE LEDGER-FILE
           OPEN INPUT LEDGER-FILE
           OPEN OUTPUT PRINT-FILE
           INITIATE TAX-REPORT
           PERFORM READ-ITEM
           PERFORM UNTIL NO-MORE
               CALL ADDTAX USING BY VALUE AMOUNT RATE
                   RETURNING TOTAL
               DISPLAY ITEM-NAME " " TOTAL
               GENERATE ITEM-LINE
               PERFORM READ-ITEM
           END-PERFORM
           TERMINATE TAX-REPORT
           DISPLAY "STATUS " LEDGER-STATUS
           CLOSE LEDGER-FILE PRINT-FILE
           STOP RUN.
       READ-ITEM.
           READ LEDGER-FILE
               AT END SET NO-MORE TO TRUE
           END-READ.
       END PROGRAM LEDGER.
