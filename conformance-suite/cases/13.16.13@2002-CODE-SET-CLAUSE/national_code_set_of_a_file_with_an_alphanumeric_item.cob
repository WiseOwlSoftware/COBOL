      *>--- conformance-case
      *> id: national_code_set_of_a_file_with_an_alphanumeric_item
      *> rules: [2002-SR-13.16.13.2-3]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.2 SR3b: without a SELECT WHEN clause, "all
      *> elementary data items of all record description entries
      *> associated with the file shall be described as usage
      *> national". R-X is of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEMIX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NATS FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "CODEMIX.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR NATIONAL IS NATS.
       01  R.
           05  R-N PIC N(3).
           05  R-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
