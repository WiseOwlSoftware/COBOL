      *>--- conformance-case
      *> id: g85_f16_03-use-85
      *> rules: [1985-GR-IX.1.3.5-L2.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.5 GRL2.1: "control is transferred according to
      *> the rules of the USE statement" §1985:IX.4.8.4 GR6: "the
      *> input-output control system returns control to the next
      *> executable statement following the input-output statement
      *> whose execution caused the exception" A READ with no AT END
      *> phrase that finds no next record (I-O status 10, an exception
      *> condition and no invalid key condition) runs the USE
      *> procedure, then control goes to the next statement. No status
      *> is critical, so the run needs no ending USE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688802.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "PB688802.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF
           LABEL RECORDS ARE STANDARD.
       01  SQREC.
           05 SQ-KEY           PIC X(4).
           05 SQ-DATA          PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SQ SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF.
       D-SQ-P.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-1.
           OPEN OUTPUT SQF.
           MOVE "A001" TO SQ-KEY.
           MOVE "DATA1" TO SQ-DATA.
           WRITE SQREC.
           CLOSE SQF.
           OPEN INPUT SQF.
           READ SQF.
           DISPLAY "R1 " FS " " SQREC.
           READ SQF.
           DISPLAY "R2 " FS.
           CLOSE SQF.
           STOP RUN.
