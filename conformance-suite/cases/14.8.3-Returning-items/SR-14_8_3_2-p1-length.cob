      *>--- conformance-case
      *> id: SR-14_8_3_2-p1-length
      *> rules: [SR-14.8.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p1): "If either the sending or
      *> the receiving operand is an alphanumeric group item, and
      *> neither of them is ..."
      *> A returning group of 4 characters against one of 5 is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
           05 A1 PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB3" AS NESTED RETURNING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
           05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB3.
       END PROGRAM RETLEN.
