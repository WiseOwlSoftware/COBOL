      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5167-file-control-without-entry
      *> rules: [1985-FMT-VII.2.2.2]
      *> portable: unverified
      *>---
      * X3.23-1985 VII 2.2.2 prints "FILE-CONTROL. {file-control-
      * entry} ...": the entry is in braces, so one is required (IV
      * 2.1.4). The paragraph below has none; it compiled and ran at
      * 85 (kb/Work PB5167). ISO 2002 brackets the entries, so the
      * refusal is the construct row file-control-entry-optional-2002
      * (COBOL0900) and the program is accepted from 2002
      * (l1c10_file_control_no_entries).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5167F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "EMPTY FILE-CONTROL".
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VII_2_2_2
      *> rules: [1985-FMT-VII.2.2.2, 1985-GR-VII.2.2.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.2.2 (THE FILE-CONTROL PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "FCTESTA".
           SELECT FILE-B ASSIGN TO "FCTESTB".
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A
           LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(5).
       FD  FILE-B
           LABEL RECORDS ARE STANDARD.
       01  REC-B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A.
           OPEN OUTPUT FILE-B.
           MOVE "AAAAA" TO REC-A.
           WRITE REC-A.
           MOVE "BBBBB" TO REC-B.
           WRITE REC-B.
           CLOSE FILE-A.
           CLOSE FILE-B.
           OPEN INPUT FILE-B.
           OPEN INPUT FILE-A.
           READ FILE-B AT END DISPLAY "EOF B".
           READ FILE-A AT END DISPLAY "EOF A".
           DISPLAY REC-A.
           DISPLAY REC-B.
           CLOSE FILE-A.
           CLOSE FILE-B.
           EXIT PROGRAM.
       END PROGRAM FCTEST.
