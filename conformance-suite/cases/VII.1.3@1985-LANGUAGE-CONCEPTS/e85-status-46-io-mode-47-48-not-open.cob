      *>--- conformance-case
      *> id: e85-status-46-io-mode-47-48-not-open
      *> rules: [1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5, I-O status 46: "A sequential READ statement is
      *> attempted on a file open in the input or I-O mode and no valid
      *> next record has been established": F1 is open in the I-O mode
      *> and the READ before met the end of the file (10). The AT END
      *> phrase does not take 46.
      *> 47: "The execution of a READ statement is attempted on a file
      *> not open in the input or I-O mode": F2 was open in the input
      *> mode and is closed.
      *> 48: "The execution of a WRITE statement is attempted on a file
      *> not open in the output": F3 was open in the output mode and is
      *> closed.
      *> Fails if the READ in the I-O mode gives 10 again, or if CLOSE
      *> leaves the open mode standing or a closed file gives another
      *> status.
      *> Each USE procedure shows the status and executes the next
      *> statement; the last one ends the run unit, so what the
      *> implementor does after a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85ST468.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85ST46A.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "E85ST46B.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
           SELECT F3 ASSIGN TO "E85ST46C.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "READ AFTER THE END " ST1.
           CLOSE F1.
           READ F2 AT END DISPLAY "F2 AT END".
           DISPLAY "F2 READ".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       D2-P.
           DISPLAY "READ, NOT OPEN " ST2.
           MOVE "NEW3" TO R3.
           WRITE R3.
           DISPLAY "F3 WRITTEN".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F3.
       D3-P.
           DISPLAY "WRITE, NOT OPEN " ST3.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "REC1" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "REC2" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           CLOSE F2.
           OPEN OUTPUT F3.
           MOVE "OLD3" TO R3.
           WRITE R3.
           CLOSE F3.
           OPEN I-O F1.
           READ F1 AT END DISPLAY "EARLY END".
           DISPLAY "FIRST READ " ST1 " " R1.
           READ F1 AT END DISPLAY "AT END " ST1.
           READ F1 AT END DISPLAY "AT END AGAIN " ST1.
           DISPLAY "F1 READ".
           STOP RUN.
