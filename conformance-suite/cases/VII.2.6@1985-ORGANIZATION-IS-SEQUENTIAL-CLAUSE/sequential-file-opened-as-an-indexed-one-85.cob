      *>--- conformance-case
      *> id: sequential-file-opened-as-an-indexed-one-85
      *> rules: [1985-GR-VII.2.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.6.3 GR1: "The file organization is established at
      *> the time a file is created and cannot subsequently be
      *> changed." SF creates the file with the records 3C, 1A and 2B
      *> in this order. The entry XF describes the same file as an
      *> indexed one and opens it in the input mode. The implementor
      *> says which attributes OPEN validates, so that OPEN may be
      *> unsuccessful or not; the program shows one and the same line
      *> for both and no I-O status. SF then still reads the three
      *> records in the order in which they were written. Fails if the
      *> entry XF gives the file the structure of an indexed one, or
      *> empties it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQASIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SEQASIX.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT XF ASSIGN TO "SEQASIX.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  S-REC PIC X(2).
       FD  XF.
       01  X-REC.
           05  X-KEY PIC X.
           05  FILLER PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-X SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON XF.
       USE-X-P.
           DISPLAY "THE OTHER ORGANIZATION WAS TRIED".
           PERFORM SHOW-P.
           STOP RUN.
       USE-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SF.
       USE-S-P.
           DISPLAY "THE SEQUENTIAL FILE IS NOT READ".
           STOP RUN.
       SHOW-P.
           OPEN INPUT SF.
           PERFORM READ-P 3 TIMES.
           CLOSE SF.
       READ-P.
           READ SF AT END MOVE "??" TO S-REC.
           DISPLAY S-REC.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT SF.
           MOVE "3C" TO S-REC.
           WRITE S-REC.
           MOVE "1A" TO S-REC.
           WRITE S-REC.
           MOVE "2B" TO S-REC.
           WRITE S-REC.
           CLOSE SF.
           OPEN INPUT XF.
           CLOSE XF.
           DISPLAY "THE OTHER ORGANIZATION WAS TRIED".
           PERFORM SHOW-P.
           STOP RUN.
