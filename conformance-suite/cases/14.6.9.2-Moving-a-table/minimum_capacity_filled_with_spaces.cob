      *>--- conformance-case
      *> id: minimum_capacity_filled_with_spaces
      *> rules: [GR-14.6.9.2-p3]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.9.2: "If the receiving table is a dynamic-capacity
      *> table specifying a minimum capacity that is higher than its
      *> current capacity, further elements are created and filled with
      *> spaces until the current capacity of the table is equal to its
      *> minimum capacity". The sending tables have one element and
      *> none; the receiving table has the minimum capacity 3 and holds
      *> OLD in each element before each MOVE.
      *> Fails if the capacity becomes that of the sending table (the
      *> CAPACITY line) or if an element past the sending table keeps
      *> its content or takes another fill (the lines of its elements).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  S1  PIC X(3) OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
       01  G0.
           05  S0  PIC X(3) OCCURS DYNAMIC CAPACITY IN C0 FROM 0.
       01  GR.
           05  SR  PIC X(3) OCCURS DYNAMIC CAPACITY IN CR FROM 3.
       PROCEDURE DIVISION.
       P1.
           MOVE "NEW" TO S1 (1)
           DISPLAY "ONE ELEMENT"
           PERFORM OLD-P
           MOVE G1 TO GR
           PERFORM SHOW-P
           DISPLAY "NO ELEMENT"
           PERFORM OLD-P
           MOVE G0 TO GR
           PERFORM SHOW-P
           STOP RUN.
       OLD-P.
           MOVE "OLD" TO SR (1) SR (2) SR (3).
       SHOW-P.
           IF CR = 3 DISPLAY "CAPACITY 3"
           ELSE DISPLAY "CAPACITY NOT 3" END-IF
           DISPLAY "[" SR (1) "][" SR (2) "][" SR (3) "]".
