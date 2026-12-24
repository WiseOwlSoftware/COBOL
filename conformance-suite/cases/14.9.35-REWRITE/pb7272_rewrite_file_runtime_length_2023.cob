      *>--- conformance-case
      *> id: pb7272_rewrite_file_runtime_length_2023
      *> rules: [GR-14.9.35.4-9, GR-14.9.35.4-16, GR-14.9.35.4-17,
      *>    DOC-A.4.13-1]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.5, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7272 - the COBOL-2023 half of
      *> pb7272_rewrite_file_implicit_record_length: REWRITE FILE
      *> file-name-1 FROM an intrinsic function on a LINE SEQUENTIAL
      *> file, and FROM a DYNAMIC LENGTH item on a record sequential one.
      *> THE RULES (cite.py --check, each OK):
      *>   §2023:14.9.35.4 GR9 a) the implicit record has "the same
      *>     class, category, usage, and length as the returned value of
      *>     the intrinsic function"; b) "the same description as
      *>     identifier-1".
      *>   §2023:14.9.35.4 GR17 b) "If the number of bytes in the data
      *>     item referenced by identifier-1 ... is greater than the
      *>     number of bytes in the record being replaced, the execution
      *>     of the REWRITE statement is unsuccessful and the I-O status
      *>     in the rewrite file connector is set to '44'"; c) if it is
      *>     less, "a sufficient number of the space character is
      *>     appended".
      *>   §2023:14.9.35.4 GR16 (record sequential: '44' unless equal).
      *>   §2023:8.5.1.10.4 a dynamic-length sending item "is treated as
      *>     a fixed-length data item whose length is the dynamic-length
      *>     elementary item's current length".
      *> EXPECTED (each line read, then rewritten):
      *>   L1 UPPER-CASE of 10 characters over a 10-character line: 00,
      *>      ABCDEFGHIJ.
      *>   L2 UPPER-CASE of 5 characters: 00, space-filled: ABCDE.
      *>   L3 UPPER-CASE of 12 characters: 44, the line kept.
      *>   D1 the dynamic item holding 10 characters: 00, KLMNOPQRST.
      *>   D2 the dynamic item holding 4 characters: 44, record kept.
      *> WHY EACH LEG CAN FAIL: a carrier sized at its maximum rather
      *> than the value's current length refuses L1, L2 and D1 with 44
      *> (PB7272); a value padded to the record's width accepts D2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7272RT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "PB7272RT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS FSL.
           SELECT FD1 ASSIGN TO "PB7272RT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSD.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  RL PIC X(10).
       FD  FD1.
       01  RD1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FSL PIC XX.
       01  FSD PIC XX.
       01  W10 PIC X(10) VALUE "abcdefghij".
       01  W5 PIC X(5) VALUE "abcde".
       01  W12 PIC X(12) VALUE "abcdefghijkl".
       01  WDYN PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           OPEN OUTPUT FL
           MOVE "LINE-1-OLD" TO RL
           WRITE RL
           MOVE "LINE-2-OLD" TO RL
           WRITE RL
           MOVE "LINE-3-OLD" TO RL
           WRITE RL
           CLOSE FL
           OPEN I-O FL
           READ FL
           REWRITE FILE FL FROM FUNCTION UPPER-CASE (W10)
           DISPLAY "L1 " FSL
           READ FL
           REWRITE FILE FL FROM FUNCTION UPPER-CASE (W5)
           DISPLAY "L2 " FSL
           READ FL
           REWRITE FILE FL FROM FUNCTION UPPER-CASE (W12)
           DISPLAY "L3 " FSL
           CLOSE FL
           OPEN INPUT FL
           PERFORM 3 TIMES
               READ FL
               DISPLAY "[" RL "]"
           END-PERFORM
           CLOSE FL
           OPEN OUTPUT FD1
           MOVE "DATA-1-OLD" TO RD1
           WRITE RD1
           MOVE "DATA-2-OLD" TO RD1
           WRITE RD1
           CLOSE FD1
           OPEN I-O FD1
           READ FD1
           MOVE "KLMNOPQRST" TO WDYN
           REWRITE FILE FD1 FROM WDYN
           DISPLAY "D1 " FSD
           READ FD1
           MOVE "WXYZ" TO WDYN
           REWRITE FILE FD1 FROM WDYN
           DISPLAY "D2 " FSD
           CLOSE FD1
           OPEN INPUT FD1
           PERFORM 2 TIMES
               READ FD1
               DISPLAY "[" RD1 "]"
           END-PERFORM
           CLOSE FD1
           STOP RUN.
