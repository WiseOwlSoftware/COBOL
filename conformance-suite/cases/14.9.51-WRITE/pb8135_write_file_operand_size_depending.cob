      *>--- conformance-case
      *> id: pb8135_write_file_operand_size_depending
      *> rules: [GR-14.9.51.4-14, 2014-GR-14.9.47.3-15,
      *>    2002-GR-14.8.47.3-14, GR-13.18.43.4-13, 2014-GR-14.9.47.3-6,
      *>    2002-GR-14.8.47.3-5, GR-14.9.51.4-8, 2014-SR-14.9.47.2-9, SR-14.9.51.3-9,
      *>    2002-SR-14.8.47.2-9]
      *> accept: {from: 2002}
      *> requires: [A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> kb/Work PB8135 - WRITE FILE file-name-1 FROM an operand whose
      *> size is outside the RECORD IS VARYING range, on a file whose
      *> DEPENDING ON item holds a size inside it.
      *> THE RULES (cite.py --check, each OK):
      *>   §2023:14.9.51.4 GR14 "The number of bytes in the runtime
      *>     representation of literal-1, the data item referenced by
      *>     identifier-1, or the record referenced by record-name-1
      *>     after any changes made to the record length by the FORMAT
      *>     clause shall not be larger than the largest or smaller
      *>     than the smallest number of bytes allowed by the RECORD IS
      *>     VARYING clause" ... "the execution of the WRITE statement
      *>     is unsuccessful and the I-O status of the write file
      *>     connector is set to '44'" (§2002:14.8.47.3 GR14 and
      *>     §2014:14.9.47.3 GR15 the same words; ALL FILES).
      *>   §2023:13.18.43.4 GR13a "If data-name-1 is specified, by the
      *>     content of the data item referenced by data-name-1": the
      *>     number of bytes in the record; GR14a: 44 when that number
      *>     is outside the range (§2002:13.16.41.3 GR13a, GR14a and
      *>     §2014:13.18.43.3 GR13a, GR14a the same).
      *> So the operand and the DEPENDING ON item are each inside the
      *> range 2 to 6, or the status is 44 and nothing is written.
      *> EXPECTED, by leg (F record sequential, K relative random, X
      *> indexed dynamic, S relative sequential):
      *>   AGREE    operand 4, item 4: 00, the 4 bytes.
      *>   LONG     operand 7, item 4: 44.   SHORT operand 1: 44.
      *>   LITERAL  literal-1 of 1 byte, item 4: 44.
      *>   REFMOD   a 7-byte reference-modified item, item 4: 44.
      *>   FUNCTION a 7-byte returned value, item 4: 44.
      *>   ITEM 7, ITEM 1  operand 4, item outside the range: 44.
      *>   LESS     operand 4, item 3: both legal, 00; GR13a makes the
      *>            record 3 bytes long, the first 3 of the operand.
      *>   MORE     operand 4, item 6: both legal, 00, 6 bytes; only
      *>            the operand's 4 are shown.
      *>   NAMED    WRITE record-name-1 FROM a 7-byte item: GR5 makes
      *>            it a MOVE to the 6-byte record and a WRITE without
      *>            FROM, so the record is measured: item 5, 00.
      *> WHY EACH LEG CAN FAIL: a compiler that measures the DEPENDING
      *> ON item alone gives 00 to LONG, SHORT, LITERAL, REFMOD and
      *> FUNCTION, cuts or pads the data and adds records (PB8135); one
      *> that measures the operand alone gives 00 to ITEM 7 and ITEM 1
      *> or writes 4 bytes for LESS; one that measures the operand of
      *> the record-name-1 form gives 44 to NAMED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8135W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8135WF.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT K ASSIGN TO "PB8135WK.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT S ASSIGN TO "PB8135WS.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT X ASSIGN TO "PB8135WX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 R PIC X(6).
       FD K RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 KR PIC X(6).
       FD S RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 SR PIC X(6).
       FD X RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 XR.
          05 XK PIC X.
          05 XD PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9.
       01 L PIC 99.
       01 M PIC 99.
       01 L-E PIC Z9.
       01 N PIC 9 VALUE 7.
       01 W1 PIC X VALUE "Z".
       01 W4 PIC X(4) VALUE "ABCD".
       01 W7 PIC X(7) VALUE "BCDEFGH".
       01 W9 PIC X(9) VALUE "MNOPQRSTU".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F K S X.
       IO-USE-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       IO-MAIN SECTION.
       MAIN.
           PERFORM RECORD-SEQUENTIAL
           PERFORM KEYED-RANDOM
           PERFORM KEYED-SEQUENTIAL
           STOP RUN.
       RECORD-SEQUENTIAL.
           OPEN OUTPUT F
           MOVE 4 TO L
           WRITE FILE F FROM W4
           DISPLAY "F AGREE    " FS
           WRITE FILE F FROM W7
           DISPLAY "F LONG     " FS
           WRITE FILE F FROM W1
           DISPLAY "F SHORT    " FS
           WRITE FILE F FROM "Y"
           DISPLAY "F LITERAL  " FS
           WRITE FILE F FROM W9 (1:N)
           DISPLAY "F REFMOD   " FS
           WRITE FILE F FROM FUNCTION LOWER-CASE (W7)
           DISPLAY "F FUNCTION " FS
           MOVE 7 TO L
           WRITE FILE F FROM W4
           DISPLAY "F ITEM 7   " FS
           MOVE 1 TO L
           WRITE FILE F FROM W4
           DISPLAY "F ITEM 1   " FS
           MOVE 3 TO L
           WRITE FILE F FROM W4
           DISPLAY "F LESS     " FS
           MOVE 6 TO L
           WRITE FILE F FROM W4
           DISPLAY "F MORE     " FS
           MOVE 5 TO L
           WRITE R FROM W7
           DISPLAY "F NAMED    " FS
           CLOSE F
           OPEN INPUT F
           PERFORM 5 TIMES
               MOVE 0 TO L
               READ F
                   AT END
                       DISPLAY "F END"
                   NOT AT END
                       MOVE L TO M
                       IF M = 6 MOVE 4 TO M END-IF
                       MOVE L TO L-E
                       DISPLAY "F " L-E " [" R (1:M) "]"
               END-READ
           END-PERFORM
           CLOSE F.
       KEYED-RANDOM.
           OPEN OUTPUT K X
           MOVE 1 TO RK
           MOVE 4 TO L
           WRITE FILE K FROM W7
           DISPLAY "K LONG     " FS
           WRITE FILE K FROM "Y"
           DISPLAY "K LITERAL  " FS
           WRITE FILE K FROM W4
           DISPLAY "K AGREE    " FS
           WRITE FILE X FROM W7
           DISPLAY "X LONG     " FS
           WRITE FILE X FROM "Y"
           DISPLAY "X LITERAL  " FS
           WRITE FILE X FROM W4
           DISPLAY "X AGREE    " FS
           CLOSE K X
           OPEN INPUT K X
           MOVE 0 TO L
           READ K INVALID KEY DISPLAY "K NONE" END-READ
           MOVE L TO L-E
           DISPLAY "K " L-E " [" KR (1:4) "]"
           MOVE 0 TO L
           READ X NEXT AT END DISPLAY "X NONE" END-READ
           MOVE L TO L-E
           DISPLAY "X " L-E " [" XR (1:4) "]"
           READ X NEXT AT END DISPLAY "X END" END-READ
           CLOSE K X.
       KEYED-SEQUENTIAL.
           OPEN OUTPUT S
           MOVE 4 TO L
           WRITE FILE S FROM W7
           DISPLAY "S LONG     " FS
           WRITE FILE S FROM W1
           DISPLAY "S SHORT    " FS
           WRITE FILE S FROM W4
           DISPLAY "S AGREE    " FS
           CLOSE S
           OPEN INPUT S
           MOVE 0 TO L
           READ S AT END DISPLAY "S NONE" END-READ
           MOVE L TO L-E
           DISPLAY "S " L-E " [" SR (1:4) "]"
           READ S AT END DISPLAY "S END" END-READ
           CLOSE S.
