      *>--- conformance-case
      *> id: pb8136_select_when_code_set_record_size
      *> rules: [GR-13.18.13.4-4, GR-13.18.43.4-13, GR-13.18.43.4-14,
      *>    GR-14.9.51.4-14, GR-14.9.35.4-16, 2014-GR-14.9.47.3-15,
      *>    2014-GR-14.9.33.3-16, 2002-GR-14.8.47.3-14,
      *>    2002-GR-14.8.33.3-16]
      *> accept: {from: 2002}
      *> constructs: [select-when-clause-2002]
      *> requires: [A.3-27, A.3-32, A.3-35, A.4.8, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The bytes that WRITE R2 sends past the end of R2 are undefined
      *> (§2023:14.9.51.4 GR13), so no more than the four bytes of R2 are
      *> shown.
      *> kb/Work PB8136 - the size rules of WRITE and REWRITE on a file
      *> with a CODE-SET clause and SELECT WHEN clauses, no FORMAT
      *> clause. A character converted by an alphabet is still one
      *> character, so no size changes on the way to the medium.
      *> THE RULES:
      *>   §2023:13.18.43.4 GR13a (§2002:13.16.41.3, §2014:13.18.43.3):
      *>     the DEPENDING ON item is the number of bytes in the record;
      *>     GR14a: 44 outside the range.
      *>   §2023:14.9.51.4 GR14 (§2002:14.8.47.3 GR14, §2014:14.9.47.3
      *>     GR15): 44 when the FILE phrase's operand is outside it.
      *>   §2023:14.9.35.4 GR16 (§2002:14.8.33.3 GR16, §2014:14.9.33.3
      *>     GR16): 44 when record-name-1 or the operand is not equal
      *>     to the record being replaced in size.
      *> EXPECTED: item 7 of at most 6 is 44; item 3 writes the three
      *> bytes ABC; the 7-byte operand is 44; the 4-byte one is ABCD;
      *> WRITE R2, four bytes, with item 6 writes the six bytes of the
      *> record area. Reading them back sets the item to 3, 4 and 6. On
      *> the fixed file a 4-byte record description and a 4-byte operand
      *> cannot replace a 6-byte record; a 6-byte operand can. Item 5
      *> over a 3-byte record is 44, item 3 replaces it.
      *> WHY EACH LEG CAN FAIL: a compiler that writes the selected
      *> entry's own width ignores the item and the operand and gives
      *> 00 to every 44 here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8136.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8136F.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT H ASSIGN TO "PB8136H.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L CODE-SET IS A-EBC.
       01 R1 SELECT WHEN RA.
          05 RT1 PIC X.
             88 RA VALUE "A".
          05 RD1 PIC X(5).
       01 R2 SELECT WHEN OTHER.
          05 RT2 PIC X.
          05 RD2 PIC X(3).
       FD H RECORD CONTAINS 6 CHARACTERS CODE-SET IS A-EBC.
       01 H1 SELECT WHEN HA.
          05 HT1 PIC X.
             88 HA VALUE "A".
          05 HD1 PIC X(5).
       01 H2 SELECT WHEN OTHER.
          05 HT2 PIC X.
          05 HD2 PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 L PIC 99.
       01 M PIC 99.
       01 W4 PIC X(4) VALUE "ABCD".
       01 W6 PIC X(6) VALUE "AVWXYZ".
       01 W7 PIC X(7) VALUE "ABCDEFG".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F H
           MOVE "ABCDEF" TO R1
           MOVE 7 TO L
           WRITE R1
           DISPLAY "W ITEM 7 " FS
           MOVE 3 TO L
           WRITE R1
           DISPLAY "W ITEM 3 " FS
           MOVE 4 TO L
           WRITE FILE F FROM W7
           DISPLAY "W OPERAND 7 " FS
           WRITE FILE F FROM W4
           DISPLAY "W OPERAND 4 " FS
           MOVE "BCDEFG" TO R1
           MOVE 6 TO L
           WRITE R2
           DISPLAY "W R2 ITEM 6 " FS
           MOVE "ABCDEF" TO H1
           WRITE H1
           MOVE "ABCDEF" TO H1
           WRITE H1
           CLOSE F H
           PERFORM SHOW-F
           OPEN I-O F H
           READ H
           MOVE "BXYZ" TO H2
           REWRITE H2
           DISPLAY "R H2 " FS
           READ H
           REWRITE FILE H FROM W4
           DISPLAY "R OPERAND 4 " FS
           CLOSE H
           OPEN I-O H
           READ H
           DISPLAY "H [" H1 "]"
           REWRITE FILE H FROM W6
           DISPLAY "R OPERAND 6 " FS
           READ F
           MOVE "AXYZ" TO R1
           MOVE 5 TO L
           REWRITE R1
           DISPLAY "R ITEM 5 " FS
           READ F
           CLOSE F H
           OPEN I-O F
           READ F
           MOVE "AXYZ" TO R1
           MOVE 3 TO L
           REWRITE R1
           DISPLAY "R ITEM 3 " FS
           CLOSE F
           PERFORM SHOW-F
           OPEN INPUT H
           READ H
           DISPLAY "H [" H1 "]"
           READ H
           DISPLAY "H [" H1 "]"
           CLOSE H
           STOP RUN.
       SHOW-F.
           OPEN INPUT F
           PERFORM 3 TIMES
               MOVE 0 TO L
               READ F
               MOVE L TO M
               IF M > 4 MOVE 4 TO M END-IF
               DISPLAY "F " FS " " L " [" R1 (1:M) "]"
           END-PERFORM
           READ F
               AT END DISPLAY "F END"
               NOT AT END DISPLAY "F MORE " L
           END-READ
           CLOSE F.
