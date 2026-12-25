      *>--- conformance-case
      *> id: suite85_minimum_length_conflict_indexed
      *> rules: [1985-GR-IX.4.4.4-18]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> MADE has variable length records of 3 to 10 characters and
      *> writes one of 10 and one of 3. "The minimum and maximum record
      *> sizes for a file are established at the time the file is
      *> created and must not subsequently be changed." (§1985:IX.4.4.4
      *> GR18) OTHER-FILE describes 5 to 10 characters for the same
      *> file: the minimum alone differs. Which attributes the OPEN
      *> statement validates is the implementor's choice, so there are
      *> two ways to conform, and both print one line (as
      *> suite85_length_conflict_indexed):
      *> - The sizes are validated: 39, and the USE procedure runs.
      *> - They are not: the record of 10 gives 00, and the record of 3,
      *>   whose length does not conform, gives 04 (§1985:IX.1.3.4).
      *> A compiler that compares the maximum sizes alone finds no
      *> conflict and gives 00 for both: NOT REPORTED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609LMI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MADE ASSIGN TO "m609lmi.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS MK
               FILE STATUS IS W-ST.
           SELECT OTHER-FILE ASSIGN TO "m609lmi.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS OK
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  MADE RECORD IS VARYING IN SIZE
           FROM 3 TO 10 CHARACTERS.
       01  M3.
           02  MK PIC XX.
           02  FILLER PIC X.
       01  M10 PIC X(10).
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
           MOVE "K1CCCCCCCC" TO M10.
           WRITE M10
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "K3A" TO M3.
           WRITE M3
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE MADE.
           OPEN INPUT MADE.
           READ MADE AT END DISPLAY "NO RECORD".
           DISPLAY "MADE " W-ST " [" M10 "]".
           CLOSE MADE.
           OPEN INPUT OTHER-FILE.
           IF W-ST NOT = "00"
               DISPLAY "UNSUCCESSFUL, NO USE PROCEDURE " W-ST
               STOP RUN.
           READ OTHER-FILE AT END ADD 1 TO FAULTS.
           IF W-ST NOT = "00" OR O10 NOT = "K1CCCCCCCC"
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
