      *>--- conformance-case
      *> id: SR-14_8_3_2-p4
      *> rules: [SR-14.8.3.2-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p4): "For an operand that is
      *> described as a variable-occurrence data item, the maximum
      *> length is used."
      *> An occurs-depending sender counts at its maximum length: all
      *> 7 characters arrive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
           05 A1 PIC X(7).
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB5" AS NESTED RETURNING A
           DISPLAY "A=[" A1 "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       LINKAGE SECTION.
       01 L.
           05 L1 PIC X(2).
           05 LT PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 5 TO N MOVE "abcdefg" TO L.
           GOBACK.
       END PROGRAM RETSUB5.
       END PROGRAM RETODO.
