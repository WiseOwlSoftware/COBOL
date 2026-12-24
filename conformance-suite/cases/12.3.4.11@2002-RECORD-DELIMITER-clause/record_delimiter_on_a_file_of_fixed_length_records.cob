      *>--- conformance-case
      *> id: record_delimiter_on_a_file_of_fixed_length_records
      *> rules: [2002-SR-12.3.4.11.2-1]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.11.2 SR1: "The RECORD DELIMITER clause may be
      *> specified only for variable-length records". RECORD
      *> CONTAINS 5 CHARACTERS gives F records of a fixed length,
      *> so the clause is illegal whatever delimiters the
      *> implementation has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFIXED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDFIXED.DAT"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 5 CHARACTERS.
       01  R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
