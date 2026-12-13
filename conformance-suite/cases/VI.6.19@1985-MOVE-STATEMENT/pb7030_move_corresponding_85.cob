      *>--- conformance-case
      *> id: pb7030_move_corresponding_85
      *> rules: [1985-SR-VI.6.19.3-2, 1985-SR-VI.6.19.3-3,
      *>     1985-SR-VI.6.19.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.3 SR2 - CORR is an abbreviation for CORRESPONDING:
      *> L1 uses CORRESPONDING and L2 CORR with the same effect. SR3 -
      *> with the CORRESPONDING phrase every identifier is a group item
      *> (G1 and G2). §1985:VI.6.19.4 - data items with the same name
      *> in both groups are moved by the rules of the MOVE statement:
      *> A (PIC 99 to PIC 999) 011 in G2, B (PIC X(3) to PIC XX) "AB"
      *> by truncation to the right, and the names C (only in G1) and D
      *> (only in G2) are untouched, so DISPLAY G2 shows 011AB44 (L1). L2 after
      *> new values in G1 shows 022CD44. SR4 - an index data item is
      *> not an operand of any MOVE here; the operands are ordinary
      *> numeric and alphanumeric items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A PIC 99 VALUE 11.
           05  B PIC X(3) VALUE "ABC".
           05  C PIC 99 VALUE 33.
       01  G2.
           05  A PIC 999 VALUE 0.
           05  B PIC XX VALUE "ZZ".
           05  D PIC 99 VALUE 44.
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "L1 " G2.
           MOVE 22 TO A OF G1.
           MOVE "CDE" TO B OF G1.
           MOVE CORR G1 TO G2.
           DISPLAY "L2 " G2.
           STOP RUN.
