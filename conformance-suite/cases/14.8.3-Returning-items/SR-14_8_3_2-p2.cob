      *>--- conformance-case
      *> id: SR-14_8_3_2-p2
      *> rules: [SR-14.8.3.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p2): "If either of the operands
      *> is a strongly-typed group item, both shall be of the same
      *> type."
      *> A group that is not strongly typed returned into a strongly
      *> typed receiver is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-A IS TYPEDEF STRONG.
           05 SA PIC X(4).
       01 A1 TYPE T-A.
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB4" AS NESTED RETURNING A1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
           05 LA PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB4.
       END PROGRAM RETSTR.
