      *>--- conformance-case
      *> id: SR-14_8_3_2-p4-short
      *> rules: [SR-14.8.3.2-p4, 2014-SR-14.8.2.1-p4,
      *>    2002-SR-14.7.2.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-14_8_3_2-p4-short-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.2 (§2014:14.8.2.1, §2002:14.7.2.1): the receiving
      *> operand "shall be of the same length as the sending operand",
      *> and "For an operand that is described as a variable-occurrence
      *> data item, the maximum length is used." The maximum length of L
      *> is 7 and A has 4 characters, the length of L while N is 2.
      *> Fails if the length is taken with the value of N, or not
      *> compared when an operand has the DEPENDING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "RETODBS" AS NESTED RETURNING A
           DISPLAY A (1:4)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETODBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       LINKAGE SECTION.
       01  L.
           05  L1 PIC X(2).
           05  LT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 2 TO N
           MOVE "abcd" TO L
           GOBACK.
       END PROGRAM RETODBS.
       END PROGRAM RETODB.
