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
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO J.
           PERFORM A1 VARYING I FROM 1 BY B UNTIL I > 5.
           PERFORM B1 VARYING I FROM 1 BY 1 UNTIL I > 2
               AFTER J FROM F BY 1 UNTIL J > 3.
           PERFORM C1 VARYING N FROM 0 BY 1 UNTIL N > LM (K).
           MOVE 1 TO K.
           PERFORM D1 VARYING V (K) FROM 1 BY 1 UNTIL V (2) > 2.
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
