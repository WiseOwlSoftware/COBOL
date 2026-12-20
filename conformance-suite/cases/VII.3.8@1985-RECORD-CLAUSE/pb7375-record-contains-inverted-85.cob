      *>--- conformance-case
      *> id: pb7375-record-contains-inverted-85
      *> rules: [1985-GR-VII.3.8.4-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7375. §1985:VII.3.8.4 GR14: "When format 3 of the
      *> RECORD clause is used, integer-4 and integer-5 refer to the
      *> minimum number of characters in the smallest size data record
      *> and the maximum number of characters in the largest size data
      *> record, respectively." COBOL-85 orders the pair by no syntax
      *> rule (5 TO 5 is legal there), but 12 TO 5 names a smallest
      *> record larger than the largest. Refused (COBOL2009, citing
      *> GR14); the leg fails if the inverted pair compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7375RI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOTE-FILE ASSIGN TO "P7375RI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  NOTE-FILE
           RECORD CONTAINS 12 TO 5 CHARACTERS.
       01  NOTE-RECORD     PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
