      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-19-2
      *> rules: [2002-GR-14.8.33.3-19, 2014-GR-14.9.33.3-19,
      *>    GR-14.9.35.4-20, GR-14.9.35.4-18, 2014-GR-14.9.33.3-17,
      *>    2002-GR-14.8.33.3-17]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR19: the number of bytes "in the runtime
      *> representation of literal-1, the data item referenced by
      *> identifier-1, or the record referenced by record-name-1"
      *> shall not be larger than the largest or smaller than the
      *> smallest the RECORD IS VARYING clause allows; otherwise the
      *> REWRITE is unsuccessful with '44'. The clause allows 2 to 6
      *> characters. REWRITE FILE FROM a literal and FROM an item, of
      *> 1 and of 7 characters, gives 44 and leaves the record; 2 and
      *> 6 are taken, and the record then has that size. A bit item of
      *> five boolean characters is one byte: 44, for bytes count. The
      *> record-name is in 2002-GR-14_8_33_3-19. The size "after any
      *> changes made to the record length by the FORMAT clause" is
      *> not shown: the representation the clause produces is the
      *> implementor's (§2002:13.16.22.3 GR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWRANGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "rwrange.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS RL-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RL
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON RL-LEN.
       01 RL-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       01 RL-LEN PIC 9 VALUE 4.
       01 LEN-E PIC X.
       01 RL-ST PIC XX.
       01 W-1 PIC X VALUE "I".
       01 W-2 PIC X(2) VALUE "IT".
       01 W-6 PIC X(6) VALUE "ITEMS6".
       01 W-7 PIC X(7) VALUE "ITEMS-7".
       01 W-BIT PIC 1(5) USAGE BIT VALUE B"10101".
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RL.
       E-1-P.
           DISPLAY "  USE " RL-ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RL
           MOVE "ABCD" TO RL-R
           WRITE RL-R
           CLOSE RL
           OPEN I-O RL
           DISPLAY "LITERAL 1"
           MOVE 4 TO RL-LEN
           REWRITE FILE RL FROM "L"
           PERFORM LOOK
           DISPLAY "LITERAL 7"
           MOVE 4 TO RL-LEN
           REWRITE FILE RL FROM "LITERAL"
           PERFORM LOOK
           DISPLAY "ITEM 1"
           MOVE 4 TO RL-LEN
           REWRITE FILE RL FROM W-1
           PERFORM LOOK
           DISPLAY "ITEM 7"
           MOVE 4 TO RL-LEN
           REWRITE FILE RL FROM W-7
           PERFORM LOOK
           DISPLAY "ITEM 5 BITS"
           MOVE 4 TO RL-LEN
           REWRITE FILE RL FROM W-BIT
           PERFORM LOOK
           DISPLAY "LITERAL 2"
           MOVE 2 TO RL-LEN
           REWRITE FILE RL FROM "LI"
           PERFORM LOOK
           DISPLAY "LITERAL 6"
           MOVE 6 TO RL-LEN
           REWRITE FILE RL FROM "LITERA"
           PERFORM LOOK
           DISPLAY "ITEM 2"
           MOVE 2 TO RL-LEN
           REWRITE FILE RL FROM W-2
           PERFORM LOOK
           DISPLAY "ITEM 6"
           MOVE 6 TO RL-LEN
           REWRITE FILE RL FROM W-6
           PERFORM LOOK
           CLOSE RL
           STOP RUN.
       LOOK.
           MOVE SPACES TO RL-R
           READ RL INVALID KEY DISPLAY "NO RECORD" END-READ
           MOVE RL-LEN TO LEN-E
           DISPLAY "  RECORD " LEN-E " " RL-R (1:RL-LEN).
