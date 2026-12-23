      *>--- conformance-case
      *> id: SR-14_8_3_2-p4-short
      *> rules: [SR-14.8.3.2-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p4): "For an operand that is
      *> described as a variable-occurrence data item, the maximum
      *> length is used."
      *> A maximum length of 7 against a 4-character receiver is
      *> refused although the current length is 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
           05 A1 PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB6" AS NESTED RETURNING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       LINKAGE SECTION.
       01 L.
           05 L1 PIC X(2).
           05 LT PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB6.
       END PROGRAM RETODB.
