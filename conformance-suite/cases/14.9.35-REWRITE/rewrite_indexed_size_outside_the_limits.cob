      *>--- conformance-case
      *> id: rewrite_indexed_size_outside_the_limits
      *> rules: [2002-GR-14.8.33.3-19, 2014-GR-14.9.33.3-19,
      *>    GR-14.9.35.4-20]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.4 GR20 (§2014:14.9.33.3 GR19, §2002:14.8.33.3
      *> GR19), RELATIVE AND INDEXED FILES: the size of the new record
      *> "shall not be larger than the largest or smaller than the
      *> smallest number of bytes allowed by the RECORD IS VARYING
      *> clause". "If this rule is violated, the execution of the
      *> REWRITE statement is unsuccessful and the I-O status in the
      *> rewrite file connector is set to '44'."
      *> The file is indexed and its clause allows 2 to 6 bytes. Records
      *> of 1 and of 7 bytes are refused: the USE procedure shows each
      *> status and goes on at the next statement, and the record stays
      *> K1AB. A record of 6 bytes, the largest, replaces it.
      *> A compiler that checks the limits of a relative file only does
      *> the REWRITE of 7 bytes and shows another record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWIXSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "rwixsz.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-K
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON IX-LEN.
       01 IX-R.
          05 IX-K PIC X(2).
          05 IX-V PIC X(4).
       WORKING-STORAGE SECTION.
       01 IX-LEN PIC 9(4) VALUE 4.
       01 LEN-E PIC Z.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX.
       E-1-P.
           DISPLAY "USE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT IX
           MOVE "K1AB" TO IX-R
           WRITE IX-R
           CLOSE IX
           OPEN I-O IX
           MOVE "K1NEWN" TO IX-R
           MOVE 1 TO IX-LEN
           REWRITE IX-R
           MOVE 7 TO IX-LEN
           REWRITE IX-R
           PERFORM LOOK
           MOVE "K1PQRS" TO IX-R
           MOVE 6 TO IX-LEN
           REWRITE IX-R
           DISPLAY "REWRITE " FS
           PERFORM LOOK
           CLOSE IX
           STOP RUN.
       LOOK.
           MOVE "K1" TO IX-R
           READ IX
           MOVE IX-LEN TO LEN-E
           DISPLAY "RECORD " IX-R (1:IX-LEN) " " LEN-E.
