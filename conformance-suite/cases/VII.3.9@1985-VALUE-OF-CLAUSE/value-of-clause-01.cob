      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_3_9_2
      *> rules: [1985-FMT-VII.3.9.2]
      *> portable: unverified
      *>---
      *> §1985:VII.3.9.2 (THE VALUE OF CLAUSE). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DATA".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           VALUE OF "F1DATA".
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5416-value-of-boolean-literal
      *> rules: [1985-FMT-VII.3.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5416. §1985:VII.3.9.2: VALUE OF implementor-name-1 IS
      *> literal-1, and a 1985 literal is "nonnumeric or numeric"
      *> (§1985:IV.4.2.2.2). The boolean literal (B"..." and BX"...") is a
      *> COBOL-2002 introduction, refused at COBOL-85 wherever it is written
      *> (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5416VB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5416VB.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           VALUE OF ID IS B"1" RETENTION IS BX"4".
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5416-value-of-national-literal
      *> rules: [1985-FMT-VII.3.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5416. §1985:VII.3.9.2: VALUE OF implementor-name-1 IS
      *> literal-1, and a 1985 literal is "nonnumeric or numeric"
      *> (§1985:IV.4.2.2.2). The national literal (N"..." and NX"...") is a
      *> COBOL-2002 introduction, refused at COBOL-85 wherever it is written
      *> (COBOL0900), here as well as in a MOVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5416VN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5416VN.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           VALUE OF ID IS N"AB" RETENTION IS NX"0041".
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5529-value-of-19-digit-literal
      *> rules: [1985-FMT-VII.3.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5529. §1985:VII.3.9.2: VALUE OF implementor-name-1 IS
      *> literal-1. A fixed-point numeric literal has at most 18 digits
      *> at COBOL-85 in this compiler, wherever it is written
      *> (COBOL0802), here as well as in a MOVE; 19 digits are legal
      *> from COBOL-2002 (pb5529_literal_capacity_value_clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5529V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5529V.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           VALUE OF ID IS 1234567890123456789.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_3_9_4-1
      *> rules: [1985-GR-VII.3.9.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.9.4 GR1 (THE VALUE OF CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "VALOFDAT".
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM VALOF.
      *>--- test
      *> id: pb5299-value-of-table-element-sequential
      *> rules: [1985-GR-VII.3.9.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5299. §1985:VII.3.9.3 SR1: data-name-1 "cannot be
      *> subscripted"; a table element reference "must be subscripted
      *> except" in the contexts §1985:IV.4.3.8.2.3 SR4 lists, and a VALUE
      *> OF clause is none of them, so E (an element of T) is refused.
      *> Refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5299SEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb5299s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           VALUE OF FILE-ID E.
       01  SF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  T. 05 E PIC X(10) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       P.  STOP RUN.
