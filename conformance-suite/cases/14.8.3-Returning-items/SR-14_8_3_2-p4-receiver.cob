      *>--- conformance-case
      *> id: SR-14_8_3_2-p4-receiver
      *> rules: [SR-14.8.3.2-p4, 2014-SR-14.8.2.1-p4,
      *>    2002-SR-14.7.2.1-p3]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.2 (SR-14.8.3.2-p4): "For an operand that is
      *> described as a variable-occurrence data item, the maximum
      *> length is used."
      *> An occurs-depending receiver counts at its maximum, AS
      *> NESTED and by name: all 7 characters arrive.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 A.
          05 A1 PIC X(2).
          05 AT1 PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01 B PIC X(7).
       PROCEDURE DIVISION.
       M-P.
           CALL "SO1" AS NESTED RETURNING A
           MOVE 5 TO N
           DISPLAY "1[" A "]"
           MOVE 2 TO N
           CALL "ODOD" RETURNING A ON EXCEPTION DISPLAY "EXC"
           END-CALL
           MOVE 5 TO N
           DISPLAY "2[" A "]"
           CALL "SO2" AS NESTED RETURNING B
           DISPLAY "3[" B "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SO1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(7).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE "abcdefg" TO L GOBACK.
       END PROGRAM SO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SO2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC 9.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC XX.
          05 LT PIC X OCCURS 1 TO 5 DEPENDING ON M.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 5 TO M MOVE "tuvwxyz" TO L
           MOVE 2 TO M GOBACK.
       END PROGRAM SO2.
       END PROGRAM ODOR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(7).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE "hijklmn" TO L GOBACK.
       END PROGRAM ODOD.
