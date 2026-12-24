      *>--- conformance-case
      *> id: code_set_of_a_file_with_a_binary_item
      *> rules: [2002-SR-13.16.13.2-3]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.2 SR3a: without a SELECT WHEN clause, "all
      *> elementary data items of all record description entries
      *> associated with the file shall be described as usage
      *> display, and any signed numeric data items shall be
      *> described with the SIGN IS SEPARATE clause". R-B is
      *> binary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEMIX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CODEMIX.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS STD.
       01  R.
           05  R-X PIC X(3).
           05  R-B PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
