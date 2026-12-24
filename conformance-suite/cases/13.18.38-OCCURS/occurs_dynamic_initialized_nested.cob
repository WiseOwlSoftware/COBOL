*>--- conformance-case
*> id: occurs_dynamic_initialized_nested
*> rules: [GR-13.18.38.4-18, 2014-GR-13.18.38.3-18]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
*> INITIALIZED: each new occurrence, those skipped over included, takes its VALUEs or the default of its category, and
*> a nested dynamic table in it starts at its own FROM with initialized occurrences.
IDENTIFICATION DIVISION.
PROGRAM-ID. DYNNES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T1.
   02 E1 OCCURS DYNAMIC FROM 2 INITIALIZED.
      03 A PIC 99 VALUE 42.
      03 B PIC X(3).
      03 C PIC 9(3).
      03 D PIC N(2).
      03 F PIC 1(3).
      03 K OCCURS 2.
         04 K1 PIC X VALUE "q".
01 T2.
   02 E2 OCCURS DYNAMIC INITIALIZED.
      03 M PIC 9 VALUE 6.
      03 N2 OCCURS DYNAMIC FROM 2 INITIALIZED.
         04 O PIC 9 VALUE 8.
PROCEDURE DIVISION.
    MOVE "zz" TO B(4)
    DISPLAY A(3) "[" B(3) "]" C(3) "[" D(3) "]" F(3) K1(3 1) K1(3 2)
    DISPLAY A(4) "[" B(4) "]" C(4) "[" D(4) "]" F(4) K1(4 1) K1(4 2)
    MOVE 1 TO O(3 4)
    DISPLAY M(1) M(2) M(3) O(3 1) O(3 3) O(3 4) O(1 2)
    STOP RUN.
