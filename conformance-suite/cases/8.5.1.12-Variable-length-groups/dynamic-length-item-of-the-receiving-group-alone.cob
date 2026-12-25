      *>--- conformance-case
      *> id: dynamic-length-item-of-the-receiving-group-alone
      *> rules: [GR-8.5.1.12.1-3, 2014-GR-8.5.1.9-3]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The general
      *>    rules of variable-length groups say which groups are
      *>    compatible."}
      *> control: move_of_groups_of_two_variable_length_items
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1 (§2014:8.5.1.9): a variable-length group may
      *> not undergo a move operation "unless the other operand is a
      *> compatible group". Rule 3: "For each dynamic-length elementary
      *> item in either group there is a corresponding dynamic-length
      *> elementary item in the other group". The only item of the
      *> sending group H4 corresponds to W1, but D1 of the receiving
      *> group has none in H4.
      *> A compiler that goes through the items of the sending group
      *> alone fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGCMPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1 PIC X(2) VALUE "AB".
           05  T1 OCCURS DYNAMIC TO 5.
               10  E1 PIC X(2).
           05  B1 PIC X(1) VALUE "m".
           05  U1 OCCURS DYNAMIC TO 5.
               10  F1 PIC X(2).
           05  C1 PIC X(2) VALUE "YZ".
       01  G0.
           05  A0 PIC X(2).
           05  T0 OCCURS DYNAMIC TO 5.
               10  E0 PIC X(2).
           05  B0 PIC X(1).
           05  U0 OCCURS DYNAMIC TO 5.
               10  F0 PIC X(2).
           05  C0 PIC X(2).
       01  G2.
           05  A2 PIC X(2).
           05  T2 OCCURS DYNAMIC TO 5.
               10  E2 PIC X(2).
           05  B2 PIC X(2).
           05  U2 OCCURS DYNAMIC TO 5.
               10  F2 PIC X(2).
           05  C2 PIC X(1).
       01  G3.
           05  A3 PIC X(2).
           05  T3 OCCURS DYNAMIC TO 5.
               10  E3 PIC X(2).
           05  B3 PIC X(1).
           05  U3 OCCURS DYNAMIC TO 5.
               10  F3 PIC X(3).
           05  C3 PIC X(2).
       01  H1.
           05  P1 PIC X(2) VALUE "PQ".
           05  D1 PIC X DYNAMIC LENGTH VALUE "abc".
           05  Q1 PIC X(2) VALUE "RS".
           05  W1 PIC X DYNAMIC LENGTH VALUE "de".
           05  Z1 PIC X(2) VALUE "TU".
       01  H0.
           05  P0 PIC X(2).
           05  D0 PIC X DYNAMIC LENGTH.
           05  Q0 PIC X(2).
           05  W0 PIC X DYNAMIC LENGTH.
           05  Z0 PIC X(2).
       01  H2.
           05  P2 PIC X(2).
           05  D2 PIC X DYNAMIC LENGTH.
           05  Q2 PIC X(3).
           05  W2 PIC X DYNAMIC LENGTH.
           05  Z2 PIC X(1).
       01  H4.
           05  P4 PIC X(2) VALUE "PQ".
           05  Q4 PIC X(2) VALUE "RS".
           05  W4 PIC X DYNAMIC LENGTH VALUE "de".
           05  Z4 PIC X(2) VALUE "TU".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "t1" TO E1 (1)
           MOVE "u1" TO F1 (1)
           MOVE "u2" TO F1 (2)
           MOVE G1 TO G0
<<         MOVE H4 TO H1
           DISPLAY A0 E0 (1) B0 F0 (1) F0 (2) C0
           DISPLAY P0 D0 Q0 W0 Z0
           STOP RUN.
