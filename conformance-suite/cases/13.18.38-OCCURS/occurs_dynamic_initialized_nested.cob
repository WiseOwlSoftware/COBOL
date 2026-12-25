*>--- conformance-case
*> id: occurs_dynamic_initialized_nested
*> rules: [GR-13.18.38.4-18, 2014-GR-13.18.38.3-18, 2014-FMT-13.18.38.1,
*>    FMT-13.18.38.2, 2014-SR-13.18.38.2-28, SR-13.18.38.3-28]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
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
01  A-E1 PIC Z9.
01  C-E1 PIC ZZ9.
01  A-E2 PIC Z9.
01  C-E2 PIC ZZ9.
01  M-E1 PIC X.
01  M-E2 PIC X.
01  M-E3 PIC X.
01  O-E1 PIC X.
01  O-E2 PIC X.
01  O-E3 PIC X.
01  O-E4 PIC X.
01  D-E1 PIC X(2).
01  D-E2 PIC X(2).
01  F-E1 PIC X(3).
01  F-E2 PIC X(3).
PROCEDURE DIVISION.
    MOVE "zz" TO B(4)
    MOVE A (3) TO A-E1
    MOVE C (3) TO C-E1
    IF D (3) = SPACES
        MOVE SPACES TO D-E1
    ELSE
        MOVE ALL "?" TO D-E1
    END-IF
    MOVE F (3) TO F-E1
    DISPLAY A-E1 "[" B(3) "]" C-E1 "[" D-E1 "]" F-E1 K1(3 1) K1(3 2)
    MOVE A (4) TO A-E2
    MOVE C (4) TO C-E2
    IF D (4) = SPACES
        MOVE SPACES TO D-E2
    ELSE
        MOVE ALL "?" TO D-E2
    END-IF
    MOVE F (4) TO F-E2
    DISPLAY A-E2 "[" B(4) "]" C-E2 "[" D-E2 "]" F-E2 K1(4 1) K1(4 2)
    MOVE 1 TO O(3 4)
    MOVE M (1) TO M-E1
    MOVE M (2) TO M-E2
    MOVE M (3) TO M-E3
    MOVE O (3 1) TO O-E1
    MOVE O (3 3) TO O-E2
    MOVE O (3 4) TO O-E3
    MOVE O (1 2) TO O-E4
    DISPLAY M-E1 M-E2 M-E3 O-E1 O-E2 O-E3 O-E4
    STOP RUN.
