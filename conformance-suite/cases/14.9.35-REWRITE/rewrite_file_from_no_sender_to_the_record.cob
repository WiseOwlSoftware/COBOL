      *>--- conformance-case
      *> id: rewrite_file_from_no_sender_to_the_record
      *> rules: [2002-SR-14.8.33.2-10, 2014-SR-14.9.33.2-9,
      *>    SR-14.9.35.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR10 (§2014:14.9.33.2 SR9, §2002:14.8.33.2
      *> SR10): "If the FILE phrase is specified, the FROM phrase
      *> shall also be specified and: a) identifier-1 shall be valid
      *> as a sending operand in a MOVE statement".
      *> The rule names no receiving operand. NV is a noninteger
      *> numeric item: a MOVE statement may send it to a numeric
      *> item, but none sends it to the alphanumeric record of the
      *> file, which is asked only "If record-name-1 is specified"
      *> (SR6; SR5 in 2014). A compiler that checks NV against the
      *> record of the file refuses the statement.
      *> NV has the size of the record that it replaces, two
      *> characters, so the statement is successful: I-O status 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWFNSR.DAT" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(2).
       WORKING-STORAGE SECTION.
       01  NV PIC 9V9 VALUE 1.5.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AB" TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE "??" TO ST.
           REWRITE FILE F FROM NV.
           DISPLAY "REWRITE=" ST.
           CLOSE F.
           STOP RUN.
