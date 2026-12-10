      *>--- conformance-case
      *> id: pb6993_record_depending_subscript_not_literal
      *> rules: [SR-13.18.43.3-6, SR-8.4.2.3.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON subscript is
      *> the data-name K, not an integer literal: WiseOwl COBOL requires
      *> each subscript of a data-name-n clause operand to be an integer
      *> literal (docs/conformance, D-CLAUSE-SUBSCRIPT), COBOL7354.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (K).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
