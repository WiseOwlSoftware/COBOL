      *>--- conformance-case
      *> id: pb7272_rewrite_file_implicit_record_length
      *> rules: [GR-14.9.35.4-9, GR-14.9.35.4-16, SR-14.9.35.3-8,
      *>    2014-GR-14.9.33.3-8, 2014-DOC-A.4.12-1,
      *>    2014-GR-14.9.33.3-16]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> kb/Work PB7272 - REWRITE FILE file-name-1 FROM a value whose
      *> length is known only at run time: an intrinsic function's
      *> returned value, a reference-modified item of variable length
      *> and an OCCURS DEPENDING group, on a record sequential file of
      *> fixed 10-byte records (and a national one of N(5)).
      *> THE RULES (cite.py --check, each OK):
      *>   §2023:14.9.35.4 GR9 "as though implicit-record-1 were a
      *>     record description entry subordinate to the file
      *>     description entry having the same class, category, usage,
      *>     and length as the returned value of the intrinsic
      *>     function" (a); "having the same description as
      *>     identifier-1" (b). §2002:14.8.33.3 GR8a/GR8b the same.
      *>   §2023:14.9.35.4 GR16 "For a record sequential file, if the
      *>     number of bytes in the data item referenced by
      *>     identifier-1, the runtime representation of literal-1, or
      *>     the record referenced by record-name-1 is not equal to the
      *>     number of bytes in the record being replaced, the
      *>     execution of the REWRITE statement is unsuccessful and the
      *>     I-O status in the rewrite file connector is set to '44'"
      *>     (§2002:14.8.33.3 GR16 the same).
      *>   §2023:14.9.35.4 GR14: an unsuccessful REWRITE updates no
      *>     record.
      *>   §2023:13.18.38.4 GR8b: an OCCURS DEPENDING group used as a
      *>     sending operand is the part its DEPENDING item specifies.
      *> EXPECTED, leg by leg (each record read, then rewritten):
      *>   1 UPPER-CASE of a 10-character item: 10 bytes, 00,
      *>     record ABCDEFGHIJ.
      *>   2 REVERSE of a 5-character item: 5 bytes, 44, record kept.
      *>   3 W12 (1:N), N = 10: 10 bytes, 00, record 0123456789.
      *>   4 W12 (1:M), M = 7: 7 bytes, 44, record kept.
      *>   5 the group WODO, count 08 and 8 occurrences: 10 bytes, 00,
      *>     record 08ABCDEFGH.
      *>   6 UPPER-CASE of a 12-character item: 12 bytes, 44, kept.
      *>   N UPPER-CASE of a 5-position national item over a N(5)
      *>     record: the same 10 bytes, 00, record HELLO.
      *> WHY EACH LEG CAN FAIL: an implicit record sized as its
      *> carrier's maximum (32767) rather than the value's current
      *> length refuses legs 1, 3, 5 and N with 44 (PB7272); one
      *> padded to the record's width accepts legs 2, 4 and 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7272RL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7272RL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FN ASSIGN TO "PB7272RN.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSN.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       FD  FN.
       01  RN PIC N(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  FSN PIC XX.
       01  W10 PIC X(10) VALUE "abcdefghij".
       01  W5 PIC X(5) VALUE "abcde".
       01  W12 PIC X(12) VALUE "0123456789XY".
       01  WN5 PIC N(5) VALUE N"hello".
       01  N PIC 99 VALUE 10.
       01  M PIC 99 VALUE 7.
       01  WODO.
           05 WC PIC 99 VALUE 8.
           05 WE PIC X OCCURS 1 TO 20 DEPENDING ON WC.
       01  I PIC 9.
       01  RN-E PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE "OLD-RECORD" TO R
               MOVE I TO R (4:1)
               WRITE R
           END-PERFORM
           CLOSE F
           MOVE "ABCDEFGH" TO WODO (3:8)
           OPEN I-O F
           READ F
           REWRITE FILE F FROM FUNCTION UPPER-CASE (W10)
           DISPLAY "1 " FS
           READ F
           REWRITE FILE F FROM FUNCTION REVERSE (W5)
           DISPLAY "2 " FS
           READ F
           REWRITE FILE F FROM W12 (1:N)
           DISPLAY "3 " FS
           READ F
           REWRITE FILE F FROM W12 (1:M)
           DISPLAY "4 " FS
           READ F
           REWRITE FILE F FROM WODO
           DISPLAY "5 " FS
           READ F
           REWRITE FILE F FROM FUNCTION UPPER-CASE (W12)
           DISPLAY "6 " FS
           CLOSE F
           OPEN INPUT F
           PERFORM 6 TIMES
               READ F
               DISPLAY "[" R "]"
           END-PERFORM
           CLOSE F
           OPEN OUTPUT FN
           MOVE N"hallo" TO RN
           WRITE RN
           CLOSE FN
           OPEN I-O FN
           READ FN
           REWRITE FILE FN FROM FUNCTION UPPER-CASE (WN5)
           DISPLAY "N " FSN
           CLOSE FN
           OPEN INPUT FN
           READ FN
           IF RN = N"HELLO"
               MOVE "HELLO" TO RN-E
           ELSE
               MOVE ALL "?" TO RN-E
           END-IF
           DISPLAY "[" RN-E "]"
           CLOSE FN
           STOP RUN.
