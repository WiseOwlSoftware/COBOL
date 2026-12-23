      *>--- conformance-case
      *> id: GR-14_6_10-p1
      *> rules: [GR-14.6.10-p1, GR-14.6.10-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.10 (GR-14.6.10-p1): "When the data items
      *> referenced by a sending and a receiving operand in any
      *> statement are identified as ..."
      *> Sending and receiving operands that share their storage:
      *> each line is the value a separate copy would give.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09A-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 3.
       01 N PIC 9(4) VALUE 10.
       01 C PIC 9(3)V99 VALUE 5.
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 2.
       01 TBL.
          05 E PIC X(6) OCCURS 3 TIMES.
       01 G PIC X(8) VALUE "ABCD1234".
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       01  N-E PIC ZZZ9.
       01  C-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO A.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           MULTIPLY B BY B.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           ADD N N N TO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           DIVIDE N INTO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           MOVE 10 TO N.
           SUBTRACT N FROM N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           COMPUTE C = C * 2 + C / 5.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           MOVE "ABC001" TO E (1).
           MOVE "XYZ042" TO E (2).
           MOVE "QQQ999" TO E (3).
           MOVE E (I) TO E (J).
           DISPLAY "E=" E (2).
           MOVE G TO G.
           DISPLAY "G=" G.
           STOP RUN.
