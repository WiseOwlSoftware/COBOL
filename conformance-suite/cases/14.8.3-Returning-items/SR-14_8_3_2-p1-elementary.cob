      *>--- conformance-case
      *> id: SR-14_8_3_2-p1-elementary
      *> rules: [SR-14.8.3.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p1): "If either the sending or
      *> the receiving operand is an alphanumeric group item, and
      *> neither of them is ..."
      *> An elementary alphanumeric sender of the same length is
      *> accepted into a group: A=wxyz.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
           05 A1 PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           CALL "A3S" AS NESTED RETURNING A
           DISPLAY "A=" A1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE "wxyz" TO L.
           GOBACK.
       END PROGRAM A3S.
       END PROGRAM A3P.
