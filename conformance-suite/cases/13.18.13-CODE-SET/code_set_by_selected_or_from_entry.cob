      *>--- conformance-case
      *> id: code_set_by_selected_or_from_entry
      *> rules: [GR-13.18.13.4-4, 2002-GR-13.16.13.3-4,
      *>    2014-GR-13.18.13.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.3-32, A.3-35, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.13.3 GR4: with SELECT WHEN clauses "a record
      *> description entry is selected by evaluation of those SELECT
      *> WHEN clauses", and with no record description entries the
      *> description used is that of the FROM operand of a WRITE or
      *> REWRITE statement with the FILE phrase.
      *> STANDARD-1 is the only alphabet used, since every
      *> implementation has it. A character written is converted to it
      *> and, read through the same alphabet, back, so the text comes
      *> back whatever character set is native. S has two entries with
      *> SELECT WHEN: the second divides the record another way. N has
      *> no entry: a group, an elementary item and a literal are the
      *> descriptions, and the file is read through B, which has a
      *> record and the same alphabet. The REWRITE replaces the first
      *> record of N by one described by its FROM item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSSELECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "cssel1.dat".
           SELECT N ASSIGN TO "cssel2.dat".
           SELECT B ASSIGN TO "cssel2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  S CODE-SET IS STD.
       01  S-ONE SELECT WHEN S-IS-ONE.
           05  S-KEY1 PIC X.
               88  S-IS-ONE VALUE "1".
           05  S-TEXT PIC X(5).
       01  S-TWO SELECT WHEN S-IS-TWO.
           05  S-KEY2 PIC X.
               88  S-IS-TWO VALUE "2".
           05  S-LEFT PIC X(2).
           05  S-RIGHT PIC X(3).
       FD  N RECORD CONTAINS 6 CHARACTERS CODE-SET IS STD.
       FD  B RECORD CONTAINS 6 CHARACTERS CODE-SET IS STD.
       01  B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  W-GROUP.
           05  W-NUM  PIC S9(3) SIGN IS TRAILING SEPARATE VALUE -45.
           05  W-TWO  PIC X(2) VALUE "ab".
       01  W-ITEM PIC X(6) VALUE "Item 2".
       01  W-NEW  PIC X(6) VALUE "NEW: 1".
       01  W-BACK PIC X(6).
       01  W-END  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S
           MOVE "1ABCDE" TO W-BACK
           WRITE FILE S FROM W-BACK
           MOVE "2FGHIJ" TO W-BACK
           WRITE FILE S FROM W-BACK
           CLOSE S
           OPEN INPUT S
           READ S AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "ONE " S-KEY1 " " S-TEXT
           READ S AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "TWO " S-KEY2 " " S-LEFT " " S-RIGHT
           CLOSE S
           OPEN OUTPUT N
           WRITE FILE N FROM W-GROUP
           WRITE FILE N FROM W-ITEM
           WRITE FILE N FROM "Lit: 3"
           CLOSE N
           PERFORM SHOW-P
           OPEN I-O N
           READ N INTO W-BACK AT END DISPLAY "NO RECORD" END-READ
           REWRITE FILE N FROM W-NEW
           CLOSE N
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE "N" TO W-END
           OPEN INPUT B
           PERFORM UNTIL W-END = "Y"
               READ B AT END MOVE "Y" TO W-END
                   NOT AT END DISPLAY "[" B-REC "]"
               END-READ
           END-PERFORM
           CLOSE B.
