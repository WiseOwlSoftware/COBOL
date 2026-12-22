      *>--- conformance-case
      *> id: SR-14_8_3_2-p1-category
      *> rules: [SR-14.8.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p1): "If either the sending or
      *> the receiving operand is an alphanumeric group item, and
      *> neither of them is ..."
      *> A group returned into a numeric item of the same length is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4).
       PROCEDURE DIVISION.
       M-P.
           CALL "RS" AS NESTED RETURNING A
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
           05 L1 PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RS.
       END PROGRAM RM.
