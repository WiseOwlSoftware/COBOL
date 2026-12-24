      *>--- conformance-case
      *> id: tables_correspond_by_their_positions
      *> rules: [GR-8.5.1.12.2-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.12.2: "Two tables correspond if at least one of
      *> them is a dynamic-capacity table and they occupy the same
      *> relative byte positions within their groups." The table DT of
      *> GD is at byte 2, as are the fixed table FT of GF and the
      *> dynamic-capacity table ET of GE. So the MOVE and the
      *> comparison of GD with each are legal, and the elements of the
      *> one go to the other (line 1: two elements of DT to FT, the
      *> third of FT is filled with spaces; line 3: three elements of
      *> FT to ET).
      *> "where the relative byte position of a dynamic capacity table
      *> in the longer group is beyond the last character of the
      *> shorter group, the dynamic capacity table is treated as if it
      *> corresponds to a space-filled fixed-length table". GS has two
      *> bytes, and the table of GD begins after them: GS and GD are
      *> equal when the elements of DT are spaces (line 4) and unequal
      *> when they are not (line 5).
      *> Fails if the tables of two groups are not taken as
      *> corresponding (the statement is refused), if an element goes
      *> to another position, or if the table beyond the end of GS is
      *> not compared with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BCOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GD.
           05  DH PIC X(2) VALUE "HH".
           05  DT PIC X(3) OCCURS DYNAMIC CAPACITY IN DC FROM 1.
       01  GE.
           05  EH PIC X(2).
           05  ET PIC X(3) OCCURS DYNAMIC CAPACITY IN ECAP FROM 1.
       01  GF.
           05  FH PIC X(2).
           05  FT PIC X(3) OCCURS 3 TIMES.
       01  GS.
           05  SH PIC X(2) VALUE "HH".
       01  C PIC 9.
       01  CX PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aaa" TO DT (1)
           MOVE "bbb" TO DT (2)
           MOVE GD TO GF
           DISPLAY "1 " FH "[" FT (1) "][" FT (2) "][" FT (3) "]"
           IF GD = GF DISPLAY "2 EQUAL"
           ELSE DISPLAY "2 UNEQUAL" END-IF
           MOVE "ccc" TO FT (3)
           MOVE GF TO GE
           MOVE ECAP TO C
           MOVE C TO CX
           DISPLAY "3 " EH CX "[" ET (1) "][" ET (2) "][" ET (3) "]"
           MOVE SPACES TO DT (1) DT (2)
           IF GS = GD DISPLAY "4 EQUAL"
           ELSE DISPLAY "4 UNEQUAL" END-IF
           MOVE "x" TO DT (2)
           IF GS = GD DISPLAY "5 EQUAL"
           ELSE DISPLAY "5 UNEQUAL" END-IF
           STOP RUN.
