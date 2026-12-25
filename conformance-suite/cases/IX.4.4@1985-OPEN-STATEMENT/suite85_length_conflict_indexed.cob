      *>--- conformance-case
      *> id: suite85_length_conflict_indexed
      *> rules: [1985-GR-IX.1.3.4-L2.1, 1985-GR-IX.4.4.4-8,
      *>    1985-GR-IX.4.4.4-18, 1985-GR-IX.4.5.4-18]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> MADE has variable length records (RECORD IS VARYING, format 2
      *> of the RECORD clause), and writes them with 15, 8 and 3
      *> characters. Its sizes, 3 to 15, are those of the file:
      *> "The minimum and maximum record sizes for a file are
      *> established at the time the file is created"
      *> (§1985:IX.4.4.4 GR18).
      *> OTHER-FILE describes 5 to 10 characters for it.
      *> "The implementor defines which of the fixed file attributes
      *> are validated during the execution of the OPEN statement"
      *> (§1985:IX.4.4.4 GR8). So there are two ways to conform:
      *> - The sizes are validated. "If during the execution of the
      *>   OPEN statement a file attribute conflict condition occurs,
      *>   the execution of the OPEN statement is unsuccessful": 39,
      *>   and the USE procedure of the file is executed.
      *> - They are not. Each READ is then successful, and the length
      *>   that does not conform gives 04 (§1985:IX.1.3.4):
      *>   the record of 15 "is truncated on the right to the maximum
      *>   size", 10 (§1985:IX.4.5.4 GR18); the record of 3
      *>   is too short; the record of 8 conforms, 00.
      *> Both print one line. A compiler that takes the sizes of the
      *> file from the description that opens it finds no conflict,
      *> and the READ of 15 or of 3 characters gives 00: NOT REPORTED.
      *> 39 may be critical, so the USE procedure ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85LCI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "s85lci.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS MK
               FILE STATUS IS W-ST.
           SELECT OTHER-FILE ASSIGN TO "s85lci.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS OK
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE RECORD IS VARYING IN SIZE
           FROM 3 TO 15 CHARACTERS.
       01  M3.
           02  MK PIC XX.
           02  FILLER PIC X.
       01  M8 PIC X(8).
       01  M15 PIC X(15).
       FD  OTHER-FILE RECORD IS VARYING IN SIZE
           FROM 5 TO 10 CHARACTERS.
       01  O5.
           02  OK PIC XX.
           02  FILLER PIC X(3).
       01  O10 PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX VALUE "--".
       01  FAULTS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OTHER-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OTHER-FILE.
       OTHER-ERR-P.
           IF W-ST = "39"
               DISPLAY "THE CONFLICT IS REPORTED"
           ELSE
               DISPLAY "WRONG STATUS " W-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT MADE.
           MOVE "K1CCCCCCCCDDDDD" TO M15.
           WRITE M15
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "K2BBBBBB" TO M8.
           WRITE M8
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "K3A" TO M3.
           WRITE M3
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE MADE.
           OPEN INPUT MADE.
           READ MADE AT END DISPLAY "NO RECORD".
           DISPLAY "MADE " W-ST " [" M15 "]".
           CLOSE MADE.
           OPEN INPUT OTHER-FILE.
           IF W-ST NOT = "00"
               DISPLAY "UNSUCCESSFUL, NO USE PROCEDURE " W-ST
               STOP RUN.
           READ OTHER-FILE AT END ADD 1 TO FAULTS.
           IF W-ST NOT = "04" OR O10 NOT = "K1CCCCCCCC"
               ADD 1 TO FAULTS.
           READ OTHER-FILE AT END ADD 1 TO FAULTS.
           IF W-ST NOT = "00" OR O10 (1:8) NOT = "K2BBBBBB"
               ADD 1 TO FAULTS.
           READ OTHER-FILE AT END ADD 1 TO FAULTS.
           IF W-ST NOT = "04" OR O10 (1:3) NOT = "K3A"
               ADD 1 TO FAULTS.
           IF FAULTS = 0
               DISPLAY "THE CONFLICT IS REPORTED"
           ELSE
               DISPLAY "THE CONFLICT IS NOT REPORTED".
           CLOSE OTHER-FILE.
           STOP RUN.
