*>--- conformance-case
*> id: pb9162_checked_statements_in_a_loop
*> rules: [GR-14.6.13.1.3-5, GR-14.9.33.4-2, 2014-GR-14.9.31.3-2, 2002-GR-14.8.31.3-2,
*>    2014-GR-14.6.12.1-p4, GR-14.6.13.1.1-p5, 2002-GR-14.5.12.1-p4]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Twelve checked statements in an inline PERFORM, more than the compiler keeps in one method
*> (docs/CONTROL_FLOW_DESIGN.md D21). What a program sees of its exceptions does not depend on that: the declarative
*> runs for each condition (§2023:14.6.13.1.3 GR5), EXCEPTION-STATUS, EXCEPTION-STATEMENT and EXCEPTION-LOCATION
*> name the condition, its statement, the program and the paragraph followed by ' OF ' and its
*> section (§2023:15.30.3 RV2 b)), and RESUME AT NEXT STATEMENT goes on after the
*> lowest statement that raised it, so inside the loop: "the applicable statement is the lowest level statement, not
*> the containing statement" (§2023:14.9.33.4 GR2 a) 3., §2014:14.9.31.3 GR2 a) 3., §2002:14.8.31.3 GR2 c))
*> (kb/Work PB9162).
*>
*> EXPECTED VALUES. Pass 1: Z(1) is 0, the DIVIDE raises EC-SIZE-ZERO-DIVIDE; the statements after it run, S(1)
*> becomes 6. Pass 2: R becomes 10 / 2 = 5; 9 + 1 does not fit S(2), the ADD raises EC-SIZE-TRUNCATION. Pass 3: as
*> pass 1. X counts ten statements in each of three passes, 30; a pass left early would make it less.
>>TURN EC-ALL CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9162A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ZX PIC X(3) VALUE "020".
01 ZT REDEFINES ZX.
   02 Z PIC 9 OCCURS 3 TIMES.
01 SX PIC X(3) VALUE "595".
01 ST REDEFINES SX.
   02 S PIC 9 OCCURS 3 TIMES.
01 I PIC 9 VALUE 0.
01 I-X REDEFINES I PIC X.
01 X PIC 9(3) VALUE 0.
01 X-X REDEFINES X PIC X(3).
01 R PIC 9(3) VALUE 0.
01 R-X REDEFINES R PIC X(3).
01 Y PIC X VALUE "A".
01 ST-NAME PIC X(20).
01 STMT PIC X(10).
01 LOC PIC X(80).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D1.
    MOVE FUNCTION EXCEPTION-STATUS TO ST-NAME.
    MOVE FUNCTION EXCEPTION-STATEMENT TO STMT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    DISPLAY I-X " " ST-NAME STMT LOC(1:19).
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M.
    PERFORM 3 TIMES
      ADD 1 TO I
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" DIVIDE 10 BY Z(I) GIVING R END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO S(I) END-IF
      IF Y = "A" ADD 1 TO X END-IF
      IF Y = "A" ADD 1 TO X END-IF
    END-PERFORM.
    DISPLAY "X " X-X " R " R-X " S " SX(1:1) SX(3:1).
    STOP RUN.
END PROGRAM PB9162A.
