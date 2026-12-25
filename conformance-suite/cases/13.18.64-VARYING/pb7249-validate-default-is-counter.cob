      *>--- conformance-case
      *> id: pb7249-validate-default-is-counter
      *> rules: [GR-13.18.64.4-3, GR-13.18.64.4-4, GR-13.18.17.4-2,
      *>    2014-GR-13.18.17.3-2, 2014-GR-13.18.64.3-4,
      *>    2014-FMT-13.18.64.1, 2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3,
      *>    2002-GR-13.16.16.3-2, 2002-GR-13.16.62.3-4,
      *>    2002-FMT-13.16.62.1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.64.4 GR4 NOTE: a VARYING counter may be "used
      *> as a source data item, as a subscript to a source data item or
      *> as part of the identifier in the DEFAULT clause". Here the
      *> DEFAULT identifier is the counter itself: GR1 makes it a
      *> temporary integer data item, so DEFAULT K names a sending
      *> operand valid for a MOVE to PIC 9 (§2023:13.18.17.3 SR2).
      *> The default of an occurrence is the counter's value for that
      *> occurrence (GR3, GR4; §2023:13.18.17.4 GR2), moved by the
      *> DESTINATION clause in place of the invalid content.
      *>   - REC: each E is "x", invalid on format; K is 1, 2, 3:
      *>     OUT-T is 1, 2, 3.
      *>   - REC2: J2 is 1, 2, 3 and K2 is FROM 5 BY 2: 5, 7, 9;
      *>     E2(2) is "4", valid, so its own content moves: OUT2-T is
      *>     5, 4, 9.
      *>   - VALIDATE T(3): the one occurrence processed is the third,
      *>     whose counter is 3 (§2023:14.9.50.4 GR7 a): OUT-T(3) is
      *>     3 and OUT-T(1), OUT-T(2) keep their zeros.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-G.
           05  OUT-T  PIC 9 OCCURS 3.
       01  OUT2-G.
           05  OUT2-T PIC 9 OCCURS 3.
       01  REC.
           05  T      OCCURS 3 VARYING K.
               10  E  PIC 9 DEFAULT K DESTINATION OUT-T(K).
       01  REC2.
           05  T2     OCCURS 3 VARYING J2 K2 FROM 5 BY 2.
               10  E2 PIC 9 DEFAULT K2 DESTINATION OUT2-T(J2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "xxx" TO REC
           MOVE ALL "0" TO OUT-G
           VALIDATE REC
           DISPLAY "1 OUT-T=[" OUT-G "]"
           MOVE "x4x" TO REC2
           MOVE ALL "0" TO OUT2-G
           VALIDATE REC2
           DISPLAY "2 OUT2-T=[" OUT2-G "]"
           MOVE ALL "0" TO OUT-G
           VALIDATE T(3)
           DISPLAY "3 OUT-T=[" OUT-G "]"
           STOP RUN.
