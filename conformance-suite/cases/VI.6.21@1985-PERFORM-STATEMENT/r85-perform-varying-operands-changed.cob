      *>--- conformance-case
      *> id: r85-perform-varying-operands-changed
      *> rules: [1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR10d: "any change to the VARYING variable
      *> (...), the BY variable (...), the AFTER variable (...), or the
      *> FROM variable (...) will be taken into consideration and will
      *> affect the operation of the PERFORM statement." And: "If
      *> identifier-2 or identifier-5 is subscripted, the subscripts
      *> are evaluated each time the content of the data item
      *> referenced by the identifier is set or augmented." And: "Any
      *> subscripting or reference modification associated with the
      *> operands specified in condition-1 or condition-2 is evaluated
      *> each time the condition is tested."
      *> A: B is 1 and becomes 3 in the range: I is 1, 4, and 7 ends
      *> it. B: F is 1 and becomes 3: J starts at 1 for I = 1 and at 3
      *> for I = 2. C: K is 1 and becomes 2, so the limit is LM (2), 3,
      *> and not LM (1), 6: the range is executed for N = 0 to 3. D: K
      *> becomes 2 after the first execution, so V (1) is set to 1 and
      *> V (2) is augmented.
      *> E: the subscript of the BY item. "If identifier-3,
      *> identifier-4, identifier-6, or identifier-7 is subscripted, the
      *> subscripts are evaluated each time the content of the data item
      *> referenced by the identifier is used in a setting or augmenting
      *> operation." BT is 1, 2, 3, 4; K is 1 and becomes 3, so H is 1,
      *> 4, 7, and 10 ends it. F: the subscript of the FROM item and of
      *> the BY item of an AFTER phrase. K is 1 and becomes 2: J is 1,
      *> 3, 5 for I = 1 and 2, 4, 6 for I = 2.
      *> G and H: GR10c for format 3: "Any subscripting or reference
      *> modification associated with the operands specified in
      *> condition-1 is evaluated each time the condition is tested." K
      *> is 1 and is increased in the range: S (3:1) is the first Y, and
      *> BT (3) is 3, each after 2 executions. The second condition ends
      *> a loop that never sees K change.
      *> J: the subscript of the AFTER item. K is 1 and becomes 2 after
      *> the first execution, so V (1) is set to 1 and V (2) is
      *> augmented: 10, 11, 12, and V (2) = 3 ends it. The second
      *> condition ends a loop that never sees K change.
      *> L: the subscript of condition-2. K is 1 and becomes 2, so the
      *> limit is LM (2), 3, and not LM (1), 6: J is 1, 2, 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PFCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  I PIC 9.
           05  J PIC 9.
       01  B PIC 9 VALUE 1.
       01  F PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       01  NG.
           05  N PIC 9 VALUE 0.
       01  LMX PIC X(2) VALUE "63".
       01  LMT REDEFINES LMX.
           05  LM PIC 9 OCCURS 2 TIMES.
       01  VX PIC X(2) VALUE "00".
       01  VT REDEFINES VX.
           05  V PIC 9 OCCURS 2 TIMES.
       01  BX PIC X(4) VALUE "1234".
       01  BXT REDEFINES BX.
           05  BT PIC 9 OCCURS 4 TIMES.
       01  S PIC X(4) VALUE "NNYN".
       01  HG.
           05  H PIC 99.
       01  CNT PIC 9.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO J.
           PERFORM A1 VARYING I FROM 1 BY B UNTIL I > 5.
           PERFORM B1 VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM F BY 1 UNTIL J > 3.
           PERFORM C1 VARYING N FROM 0 BY 1 UNTIL N > LM (K).
           MOVE 1 TO K.
           PERFORM D1 VARYING V (K) FROM 1 BY 1 UNTIL V (2) > 2.
           MOVE 1 TO K.
           PERFORM E1 VARYING H FROM 1 BY BT (K) UNTIL H > 7.
           MOVE 1 TO K.
           PERFORM F1 VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM BT (K) BY BT (K) UNTIL J > 6.
           MOVE 1 TO K.
           MOVE 0 TO CNT.
           PERFORM G1 UNTIL S (K:1) = "Y" OR CNT > 5.
           MOVE CNT TO CNT-E.
           DISPLAY "G " CNT-E.
           MOVE 1 TO K.
           MOVE 0 TO CNT.
           PERFORM G1 UNTIL BT (K) = 3 OR CNT > 5.
           MOVE CNT TO CNT-E.
           DISPLAY "H " CNT-E.
           MOVE "00" TO VX.
           MOVE 1 TO K.
           PERFORM J1 VARYING I FROM 1 BY 1 UNTIL I > 1
               AFTER V (K) FROM 1 BY 1 UNTIL V (2) > 2 OR V (1) > 5.
           MOVE 1 TO K.
           PERFORM L1 VARYING I FROM 1 BY 1 UNTIL I > 1
               AFTER J FROM 1 BY 1 UNTIL J > LM (K).
           STOP RUN.
       A1.
           DISPLAY "A " G.
           MOVE 3 TO B.
       B1.
           DISPLAY "B " G.
           MOVE 3 TO F.
       C1.
           DISPLAY "C " NG.
           MOVE 2 TO K.
       D1.
           DISPLAY "D " VX.
           MOVE 2 TO K.
       E1.
           DISPLAY "E " HG.
           MOVE 3 TO K.
       F1.
           DISPLAY "F " G.
           MOVE 2 TO K.
       G1.
           ADD 1 TO CNT.
           IF K < 4 ADD 1 TO K.
       J1.
           DISPLAY "J " VX.
           MOVE 2 TO K.
       L1.
           DISPLAY "L " G.
           MOVE 2 TO K.
