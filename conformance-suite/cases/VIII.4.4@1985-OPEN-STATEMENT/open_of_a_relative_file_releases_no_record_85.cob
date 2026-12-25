      *>--- conformance-case
      *> id: open_of_a_relative_file_releases_no_record_85
      *> rules: [1985-GR-VIII.4.4.4-6]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.4 GR6: "Execution of the OPEN statement does
      *> not obtain or release the first data record." EMPTY: the file
      *> is opened OUTPUT with TEN in its record area and closed
      *> without a WRITE. The first READ is at end, so the OPEN
      *> released nothing. I-O: the file has the records 1 and 2. OPEN
      *> I-O with a third text in the record area, then CLOSE. A
      *> sequential reading finds the two records and the end, and the
      *> first READ after the OPEN gives record 1, so the OPEN obtained
      *> nothing either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELNOREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELNOREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  RR PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "TEN" TO RR.
           OPEN OUTPUT RELF.
           CLOSE RELF.
           OPEN INPUT RELF.
           READ RELF AT END DISPLAY "EMPTY " ST.
           CLOSE RELF.
           OPEN OUTPUT RELF.
           MOVE "ONE" TO RR.
           WRITE RR INVALID KEY DISPLAY "BAD WRITE".
           MOVE "TWO" TO RR.
           WRITE RR INVALID KEY DISPLAY "BAD WRITE".
           CLOSE RELF.
           MOVE "TEN" TO RR.
           OPEN I-O RELF.
           CLOSE RELF.
           OPEN INPUT RELF.
           PERFORM 3 TIMES
               READ RELF
                   AT END DISPLAY "AT END " ST
                   NOT AT END DISPLAY "READ " RR
               END-READ
           END-PERFORM.
           CLOSE RELF.
           STOP RUN.
