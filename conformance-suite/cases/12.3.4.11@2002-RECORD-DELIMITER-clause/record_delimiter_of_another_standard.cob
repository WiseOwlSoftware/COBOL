      *>--- conformance-case
      *> id: record_delimiter_of_another_standard
      *> rules: [2002-FMT-12.3.4.11.1]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.11.1: the operand is STANDARD-1 or a feature-
      *> name of the implementor. STANDARD-2 is a reserved word
      *> (§2002:8.3.1.1.3) and so can be neither. The accepted
      *> forms are the implementor's: STANDARD-1 needs a magnetic
      *> tape file (§2002:12.3.4.11.3 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDELIM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDELIM2.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS STANDARD-2.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS.
       01  FR PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
