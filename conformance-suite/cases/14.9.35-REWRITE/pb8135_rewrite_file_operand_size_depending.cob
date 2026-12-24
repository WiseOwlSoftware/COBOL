      *>--- conformance-case
      *> id: pb8135_rewrite_file_operand_size_depending
      *> rules: [GR-9.1.13.7-4, GR-14.9.35.4-16, GR-14.9.35.4-20,
      *>    GR-14.9.35.4-18, 2014-GR-14.9.33.3-16, 2014-GR-14.9.33.3-19,
      *>    2002-GR-14.8.33.3-16, 2002-GR-14.8.33.3-19,
      *>    GR-13.18.43.4-13]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> kb/Work PB8135 - REWRITE FILE file-name-1 FROM an operand of
      *> the wrong size on a file with RECORD IS VARYING ... DEPENDING
      *> ON, where the DEPENDING ON item holds the right one.
      *> THE RULES (cite.py --check, each OK):
      *>   §2023:14.9.35.4 GR16 (record sequential) "if the number of
      *>     bytes in the data item referenced by identifier-1, the
      *>     runtime representation of literal-1, or the record
      *>     referenced by record-name-1 is not equal to the number of
      *>     bytes in the record being replaced" the REWRITE is
      *>     unsuccessful, '44' (§2002:14.8.33.3 GR16 and
      *>     §2014:14.9.33.3 GR16 the same, for sequential files).
      *>   §2023:14.9.35.4 GR20 (relative and indexed) "The number of
      *>     bytes in the runtime representation of literal-1, the data
      *>     item referenced by identifier-1, or the record referenced
      *>     by record-name-1" ... "shall not be larger than the
      *>     largest or smaller than the smallest number of bytes
      *>     allowed by the RECORD IS VARYING clause", else '44'
      *>     (§2002:14.8.33.3 GR19, §2014:14.9.33.3 GR19 the same).
      *>     GR18: the size may differ from the replaced record's.
      *>   §2023:13.18.43.4 GR13a: the DEPENDING ON item's content is
      *>     the number of bytes in the record; GR14a: 44 when it is
      *>     outside the range (§2002:13.16.41.3 and §2014:13.18.43.3
      *>     GR13a, GR14a the same).
      *>   §2023:14.9.35.4 GR14: a REWRITE that fails updates nothing.
      *> EXPECTED on F (every record is KEEP, 4 bytes, and each READ
      *> sets the item to 4):
      *>   AGREE operand 4, item 4: 00.  LONG operand 5, SHORT operand
      *>   3, LITERAL of 3, FUNCTION value of 7, item 4: 44 each.
      *>   ITEM 3 operand 4, item 3: the record of 3 bytes is not of
      *>   the replaced size, 44.  BOTH 5 operand 5, item 5: 44.
      *>   NAMED REWRITE record-name-1 FROM a 7-byte item: a MOVE to
      *>   the record, then the record is measured: item 4, 00.
      *> EXPECTED on K (relative dynamic), X (indexed random), then on
      *> the same two files S and Y with ACCESS MODE SEQUENTIAL:
      *>   LONG operand 7, SHORT operand 1, LITERAL of 7, item 4 (or
      *>   the size the READ left): 44.  ITEM 7, ITEM 1 operand 4, item
      *>   outside the range: 44.  AGREE: 00 at the new size.
      *>   LESS operand 5, item 3: both legal, 00, a record of 3 bytes.
      *>   MORE operand 5, item 6: both legal, 00, 6 bytes; only the
      *>   operand's 5 are shown.
      *> WHY EACH LEG CAN FAIL: a compiler that measures the DEPENDING
      *> ON item alone gives 00 to LONG, SHORT, LITERAL and FUNCTION
      *> and cuts or pads the data (PB8135); one that measures the
      *> operand alone gives 00 to ITEM 3 and ITEM 7 or writes 5 bytes
      *> for LESS; one that holds a keyed REWRITE to the replaced size
      *> refuses AGREE; one that measures the operand of the
      *> record-name-1 form gives 44 to NAMED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8135R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8135RF.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT K ASSIGN TO "PB8135RK.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT S ASSIGN TO "PB8135RK.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT X ASSIGN TO "PB8135RX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS XK FILE STATUS IS FS.
           SELECT Y ASSIGN TO "PB8135RX.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS YK FILE STATUS IS FS.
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
       FD Y RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L.
       01 YR.
          05 YK PIC X.
          05 YD PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9.
       01 L PIC 99.
       01 M PIC 99.
       01 W1 PIC X VALUE "A".
       01 W3 PIC X(3) VALUE "ABC".
       01 W4 PIC X(4) VALUE "ABCD".
       01 W5 PIC X(5) VALUE "ABCDE".
       01 W7 PIC X(7) VALUE "ABCDEFG".
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM RECORD-SEQUENTIAL
           PERFORM RELATIVE-DYNAMIC
           PERFORM INDEXED-RANDOM
           PERFORM KEYED-SEQUENTIAL
           STOP RUN.
       RECORD-SEQUENTIAL.
           OPEN OUTPUT F
           MOVE 4 TO L
           MOVE "KEEP" TO R
           PERFORM 8 TIMES WRITE R END-PERFORM
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE FILE F FROM W4
           DISPLAY "F AGREE    " FS
           READ F
           REWRITE FILE F FROM W5
           DISPLAY "F LONG     " FS
           READ F
           REWRITE FILE F FROM W3
           DISPLAY "F SHORT    " FS
           READ F
           REWRITE FILE F FROM "ABC"
           DISPLAY "F LITERAL  " FS
           READ F
           REWRITE FILE F FROM FUNCTION LOWER-CASE (W7)
           DISPLAY "F FUNCTION " FS
           READ F
           MOVE 3 TO L
           REWRITE FILE F FROM W4
           DISPLAY "F ITEM 3   " FS
           READ F
           MOVE 5 TO L
           REWRITE FILE F FROM W5
           DISPLAY "F BOTH 5   " FS
           READ F
           REWRITE R FROM W7
           DISPLAY "F NAMED    " FS
           CLOSE F
           OPEN INPUT F
           PERFORM 8 TIMES
               READ F
               MOVE L TO L-E
               DISPLAY "F " L-E " [" R (1:4) "]"
           END-PERFORM
           CLOSE F.
       RELATIVE-DYNAMIC.
           OPEN OUTPUT K
           MOVE 4 TO L
           PERFORM VARYING RK FROM 1 BY 1 UNTIL RK > 2
               MOVE "KEEP" TO KR
               WRITE KR
           END-PERFORM
           CLOSE K
           OPEN I-O K
           MOVE 1 TO RK
           REWRITE FILE K FROM W7
           DISPLAY "K LONG     " FS
           REWRITE FILE K FROM W1
           DISPLAY "K SHORT    " FS
           REWRITE FILE K FROM "ABCDEFG"
           DISPLAY "K LITERAL  " FS
           MOVE 7 TO L
           REWRITE FILE K FROM W4
           DISPLAY "K ITEM 7   " FS
           PERFORM SHOW-K
           MOVE 3 TO L
           REWRITE FILE K FROM W3
           DISPLAY "K AGREE    " FS
           PERFORM SHOW-K
           MOVE 6 TO L
           REWRITE FILE K FROM W5
           DISPLAY "K MORE     " FS
           PERFORM SHOW-K
           MOVE 3 TO L
           REWRITE FILE K FROM W5
           DISPLAY "K LESS     " FS
           PERFORM SHOW-K
           CLOSE K.
       SHOW-K.
           MOVE 0 TO L
           READ K INVALID KEY DISPLAY "K NONE" END-READ
           MOVE L TO M
           IF M = 6 MOVE 5 TO M END-IF
           MOVE L TO L-E
           DISPLAY "K " L-E " [" KR (1:M) "]".
       INDEXED-RANDOM.
           OPEN OUTPUT X
           MOVE 4 TO L
           MOVE "AEEP" TO XR
           WRITE XR
           CLOSE X
           OPEN I-O X
           REWRITE FILE X FROM W7
           DISPLAY "X LONG     " FS
           REWRITE FILE X FROM W1
           DISPLAY "X SHORT    " FS
           MOVE 1 TO L
           REWRITE FILE X FROM W4
           DISPLAY "X ITEM 1   " FS
           PERFORM SHOW-X
           MOVE 5 TO L
           REWRITE FILE X FROM W5
           DISPLAY "X AGREE    " FS
           PERFORM SHOW-X
           CLOSE X.
       SHOW-X.
           MOVE 0 TO L
           MOVE "A" TO XK
           READ X INVALID KEY DISPLAY "X NONE" END-READ
           MOVE L TO L-E
           DISPLAY "X " L-E " [" XR (1:L) "]".
       KEYED-SEQUENTIAL.
           OPEN I-O S Y
           READ S
           REWRITE FILE S FROM W7
           DISPLAY "S LONG     " FS
           READ S
           MOVE 5 TO L
           REWRITE FILE S FROM W5
           DISPLAY "S AGREE    " FS
           READ Y
           REWRITE FILE Y FROM W1
           DISPLAY "Y SHORT    " FS
           CLOSE S Y
           OPEN INPUT S Y
           READ S
           MOVE L TO L-E
           DISPLAY "S " L-E " [" SR (1:L) "]"
           READ S
           MOVE L TO L-E
           DISPLAY "S " L-E " [" SR (1:L) "]"
           READ Y
           MOVE L TO L-E
           DISPLAY "Y " L-E " [" YR (1:L) "]"
           CLOSE S Y.
