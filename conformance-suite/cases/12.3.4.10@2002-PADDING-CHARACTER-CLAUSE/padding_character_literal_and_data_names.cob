      *>--- conformance-case
      *> id: padding_character_literal_and_data_names
      *> rules: [2002-SR-12.3.4.10.2-1, 2002-SR-12.3.4.10.2-2,
      *>    2002-SR-12.3.4.10.2-3]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> Every operand the clause allows. §2002:12.3.4.10.2 SR1: a
      *> literal of one alphanumeric character, F1. A figurative
      *> constant may stand for the literal (§2002:8.3.1.2.5.2
      *> SR1), F2.
      *> SR2: the data-name may be qualified, F3: PAD-CHAR is in
      *> two groups. SR3: it is an item of one alphanumeric
      *> character of the working-storage section (F3), the local-
      *> storage section (F4) or the linkage section (F5, in the
      *> contained program).
      *> No record holds a padding character, so what padding does
      *> depends on the device (GR2) and does not show: each record
      *> is read back as it was written.
      *> Fails if one of the operands is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADOPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PADOPER1.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*".
           SELECT F2 ASSIGN TO "PADOPER2.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS SPACE.
           SELECT F3 ASSIGN TO "PADOPER3.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR OF G1.
           SELECT F4 ASSIGN TO "PADOPER4.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS LPAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       WORKING-STORAGE SECTION.
       01  G1.
           05  PAD-CHAR PIC X VALUE "*".
       01  G2.
           05  PAD-CHAR PIC X VALUE "#".
       01  W-PAD PIC X VALUE "#".
       LOCAL-STORAGE SECTION.
       01  LPAD PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCD" TO R1
           WRITE R1
           CLOSE F1
           MOVE "NONE" TO R1
           OPEN INPUT F1
           READ F1
           DISPLAY "F1 " R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "EFGH" TO R2
           WRITE R2
           CLOSE F2
           MOVE "NONE" TO R2
           OPEN INPUT F2
           READ F2
           DISPLAY "F2 " R2
           CLOSE F2
           OPEN OUTPUT F3
           MOVE "IJKL" TO R3
           WRITE R3
           CLOSE F3
           MOVE "NONE" TO R3
           OPEN INPUT F3
           READ F3
           DISPLAY "F3 " R3
           CLOSE F3
           OPEN OUTPUT F4
           MOVE "MNOP" TO R4
           WRITE R4
           CLOSE F4
           MOVE "NONE" TO R4
           OPEN INPUT F4
           READ F4
           DISPLAY "F4 " R4
           CLOSE F4
           CALL "PADOPERL" USING W-PAD
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADOPERL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F5 ASSIGN TO "PADOPER5.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS LK-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F5.
       01  R5 PIC X(4).
       LINKAGE SECTION.
       01  LK-PAD PIC X.
       PROCEDURE DIVISION USING LK-PAD.
       MAIN-PARA.
           OPEN OUTPUT F5
           MOVE "QRST" TO R5
           WRITE R5
           CLOSE F5
           MOVE "NONE" TO R5
           OPEN INPUT F5
           READ F5
           DISPLAY "F5 " R5
           CLOSE F5
           EXIT PROGRAM.
       END PROGRAM PADOPERL.
       END PROGRAM PADOPER.
