      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-19
      *> rules: [2002-GR-14.8.33.3-19]
      *> accept: [2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR19: the size of the new record "shall not
      *> be larger than the largest or smaller than the smallest
      *> number of bytes allowed by the RECORD IS VARYING clause",
      *> "If this rule is violated, the execution of the REWRITE
      *> statement is unsuccessful and the I-O status in the rewrite
      *> file connector is set to '44'." The clause allows 2 to 6.
      *> Lengths 1 and 7 are refused, the USE procedure shows each
      *> status and goes on at the next statement, and the record
      *> stays ABCD. Length 3 is allowed in a relative file and
      *> replaces it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVARY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "rwvary.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RL
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON RL-LEN.
       01 RL-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       01 RL-LEN PIC 9(4) VALUE 4.
       01 LEN-E PIC Z.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RL.
       E-1-P.
           DISPLAY "USE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RL
           MOVE "ABCD" TO RL-R
           WRITE RL-R
           CLOSE RL
           OPEN I-O RL
           MOVE "NEWNEW" TO RL-R
           MOVE 1 TO RL-LEN
           REWRITE RL-R
           MOVE 7 TO RL-LEN
           REWRITE RL-R
           PERFORM LOOK
           MOVE "PQR" TO RL-R
           MOVE 3 TO RL-LEN
           REWRITE RL-R
           DISPLAY "REWRITE " FS
           PERFORM LOOK
           CLOSE RL
           STOP RUN.
       LOOK.
           MOVE SPACES TO RL-R
           READ RL
           MOVE RL-LEN TO LEN-E
           DISPLAY "RECORD " RL-R (1:RL-LEN) " " LEN-E.
