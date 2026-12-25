      *>--- conformance-case
      *> id: move_typed_group_to_same_type
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of move-literal-to-typed-group,
      *> move-plain-group-to-typed-group and
      *> move-typed-group-to-another-type: the sending operand is a
      *> group item of the type of the receiving one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSAMTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PAIR-T TYPEDEF STRONG.
          05 P1 PIC X(3).
       01 OTHER-T TYPEDEF STRONG.
          05 O1 PIC X(3).
       01 PLAIN-G.
          05 PG1 PIC X(3) VALUE "XYZ".
       01 O-SND TYPE OTHER-T.
       01 T-SND TYPE PAIR-T.
       01 T-RCV TYPE PAIR-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO P1 OF T-SND
           MOVE "XYZ" TO O1 OF O-SND
           MOVE T-SND TO T-RCV
           DISPLAY "[" P1 OF T-RCV "]"
           STOP RUN.
