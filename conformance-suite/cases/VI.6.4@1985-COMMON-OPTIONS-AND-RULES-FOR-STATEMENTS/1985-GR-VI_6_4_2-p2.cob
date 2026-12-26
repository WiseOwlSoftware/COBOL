      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_2-p2
      *> rules: [1985-GR-VI.6.4.2-3, 1985-GR-VI.6.4.2-p2, 1985-GR-VI.6.4.2-p3, 1985-GR-VI.6.4.2-p4, 1985-GR-VI.6.4.2-p5, 1985-GR-VI.6.4.4-p1,
      *>    2014-GR-14.7.4-L2.2, 2014-GR-14.7.4-L2.3, 2014-GR-14.7.4-p6,
      *>    2014-GR-14.7.5-p4, 2014-GR-14.7.4-p1, 2002-GR-14.6.4-L2.2,
      *>    2002-GR-14.6.4-L2.3,
      *>    GR-14.7.5-L2.3, GR-14.7.6-p4, 2002-GR-14.6.5-p4,
      *>    2002-GR-14.6.4-p1, GR-14.7.5-p1, GR-14.7.5-p6,
      *>    1985-GR-VI.6.4.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.2 p2; §1985:VI.6.4.2 p3; §1985:VI.6.4.2 p4;
      *> §1985:VI.6.4.2 p5; §1985:VI.6.4.4 p1 (COMMON OPTIONS AND RULES
      *> FOR STATEMENTS). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-11.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-11 probe a2-size-error-control (PB5453), fixed, --std 85.
      * VI.6.4.2 p2: ON SIZE ERROR -> affected resultants unchanged,
      *   unaffected stored, handler runs after the operations, an
      *   explicit transfer (GO TO) in it is obeyed, otherwise control
      *   goes to the end and NOT ON SIZE ERROR is ignored.
      * VI.6.4.2 p3: no ON SIZE ERROR -> unaffected stored, control to
      *   the end, NOT ON SIZE ERROR ignored (affected value undefined,
      *   so never shown).
      * VI.6.4.2 p4: no size error -> ON SIZE ERROR ignored; NOT ON
      *   SIZE ERROR runs (a GO TO in it is obeyed), else control to
      *   the end of the statement.
      *   GR3: L4 is 98 + 1, the largest value of A. It does not
      *   exceed it, so no size error condition exists.
      * VI.6.4.2 p5: ADD/SUBTRACT CORRESPONDING -> the handler runs
      *   only after every individual operation.
      *   (L7: 10 - (-95) = 105 exceeds X OF G2; Y gets 10 - 5.)
      * L9, L10: "If a procedure branching or conditional statement
      *   which causes explicit transfer of control is executed": the
      *   transfer is that of an IF statement in the phrase. The rest
      *   of the phrase, the other phrase and the statement after
      *   END-ADD are not executed.
      * VI.6.4.4 p1: ADD, COMPUTE, DIVIDE, MULTIPLY and SUBTRACT are
      *   the arithmetic statements: each takes ON SIZE ERROR.
      * Expected:
      *   L1 SE A=98 B=15
      *   L2 GOTO-SE
      *   L3 END B=20
      *   L4 NOSE A=99
      *   L5 GOTO-NOSE
      *   L6 END A=00
      *   L7 SE X=10 Y=05
      *   L8 SE-ADD SE-SUB SE-MUL SE-DIV SE-CMP
      *   L9 IF-SE
      *   L10 IF-NOSE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A2SIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 99 VALUE 98.
       01  B       PIC 99 VALUE 10.
       01  M       PIC X(40) VALUE SPACES.
       01  M-P PIC 99 VALUE 1.
       01  G1.
           05  X   PIC S99 VALUE -95.
           05  Y   PIC 99 VALUE 05.
       01  G2.
           05  X   PIC 99 VALUE 10.
           05  Y   PIC 99 VALUE 10.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  X-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       PROCEDURE DIVISION.
       L1-PARA.
           ADD 5 TO A B
               ON SIZE ERROR
               MOVE A TO A-E
               MOVE B TO B-E
               DISPLAY "L1 SE A=" A-E " B=" B-E
               NOT ON SIZE ERROR
               DISPLAY "L1 WRONG NOSE"
           END-ADD.
       L2-PARA.
           ADD 5 TO A
               ON SIZE ERROR GO TO L2-TARGET
           END-ADD.
           DISPLAY "L2 WRONG FELL THROUGH".
       L2-TARGET.
           DISPLAY "L2 GOTO-SE".
       L3-PARA.
           ADD 5 TO A B
               NOT ON SIZE ERROR
               DISPLAY "L3 WRONG NOSE"
           END-ADD.
           MOVE B TO B-E
           DISPLAY "L3 END B=" B-E.
       L4-PARA.
           MOVE 98 TO A.
           ADD 1 TO A
               ON SIZE ERROR
               DISPLAY "L4 WRONG SE"
               NOT ON SIZE ERROR
               MOVE A TO A-E
               DISPLAY "L4 NOSE A=" A-E
           END-ADD.
       L5-PARA.
           MOVE 0 TO A.
           ADD 1 TO A
               ON SIZE ERROR
               DISPLAY "L5 WRONG SE"
               NOT ON SIZE ERROR GO TO L5-TARGET
           END-ADD.
           DISPLAY "L5 WRONG FELL THROUGH".
       L5-TARGET.
           DISPLAY "L5 GOTO-NOSE".
       L6-PARA.
           MOVE 1 TO A.
           SUBTRACT 1 FROM A
               ON SIZE ERROR
               DISPLAY "L6 WRONG SE"
           END-SUBTRACT.
           MOVE A TO A-E
           DISPLAY "L6 END A=" A-E.
       L7-PARA.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR
               MOVE X OF G2 TO X-E1
               MOVE Y OF G2 TO Y-E1
               DISPLAY "L7 SE X=" X-E1
                   " Y=" Y-E1
               NOT ON SIZE ERROR
               DISPLAY "L7 WRONG NOSE"
           END-SUBTRACT.
       L8-PARA.
           MOVE 99 TO A.
           ADD 1 TO A ON SIZE ERROR
               STRING " SE-ADD" DELIMITED BY SIZE
                   INTO M WITH POINTER M-P END-STRING
           END-ADD.
           MOVE 0 TO A.
           SUBTRACT 100 FROM A ON SIZE ERROR
               STRING " SE-SUB" DELIMITED BY SIZE
                   INTO M WITH POINTER M-P END-STRING
           END-SUBTRACT.
           MOVE 50 TO A.
           MULTIPLY 2 BY A ON SIZE ERROR
               STRING " SE-MUL" DELIMITED BY SIZE
                   INTO M WITH POINTER M-P END-STRING
           END-MULTIPLY.
           MOVE 0 TO B.
           DIVIDE B INTO A ON SIZE ERROR
               STRING " SE-DIV" DELIMITED BY SIZE
                   INTO M WITH POINTER M-P END-STRING
           END-DIVIDE.
           COMPUTE A = 99 + 1 ON SIZE ERROR
               STRING " SE-CMP" DELIMITED BY SIZE
                   INTO M WITH POINTER M-P END-STRING
           END-COMPUTE.
           DISPLAY "L8" M.
       L9-PARA.
           MOVE 98 TO A.
           MOVE 0 TO B.
           ADD 5 TO A
               ON SIZE ERROR
               IF B = 0 GO TO L9-TARGET END-IF
               DISPLAY "L9 WRONG SE GOES ON"
               NOT ON SIZE ERROR
               DISPLAY "L9 WRONG NOSE"
           END-ADD.
           DISPLAY "L9 WRONG FELL THROUGH".
       L9-TARGET.
           DISPLAY "L9 IF-SE".
       L10-PARA.
           MOVE 98 TO A.
           ADD 1 TO A
               ON SIZE ERROR
               DISPLAY "L10 WRONG SE"
               NOT ON SIZE ERROR
               IF B = 0 GO TO L10-TARGET END-IF
               DISPLAY "L10 WRONG NOSE GOES ON"
           END-ADD.
           DISPLAY "L10 WRONG FELL THROUGH".
       L10-TARGET.
           DISPLAY "L10 IF-NOSE".
           STOP RUN.
