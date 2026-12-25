*>--- conformance-case
*> id: validate_status_of_groups_and_in_order
*> rules: [GR-14.9.50.4-6, 2014-GR-14.9.46.3-6, 2002-GR-14.8.46.3-6]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR6 (§2014:14.9.46.3 GR6), the group items and the order of
*> the VALIDATE-STATUS clauses. A group is invalid on a kind when an item
*> subordinate to it is, and when its own check fails.
*> Run 1, FL = 1:
*>   M1 "R": A is invalid on relation, and so is its group G1.
*>   M2 "C": the content XX of G2 is a value of its level-88 entry IS INVALID;
*>     B and C, each X, have no check of their own.
*>   M3 "R": the INVALID clause of G3 holds; D has none.
*>   M4 "V": B is valid.
*>   M5 "V": its VALIDATE-STATUS clause sends M4, whose entry stands before
*>     that of M5, so M4 is updated already; in another order M5 shows "*".
*> Run 2, FL = 0 and XY in G2: every item is valid, so M1, M2 and M3 are
*> initialized to spaces, and M4 and M5 are as before.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALSTGRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FL PIC 9 VALUE 1.
01 REC.
   05 G1.
      10 A PIC X INVALID WHEN FL = 1.
   05 G2.
      88 VALUE "XX" IS INVALID.
      10 B PIC X.
      10 C PIC X.
   05 G3 INVALID WHEN FL = 1.
      10 D PIC X.
01 MSGS.
   05 M1 PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR G1.
   05 M2 PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR G2.
   05 M3 PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR G3.
   05 M4 PIC X VALIDATE-STATUS "V" WHEN NO ERROR FOR B.
   05 M5 PIC X VALIDATE-STATUS M4 WHEN NO ERROR FOR B.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AXXD" TO REC
    MOVE "*****" TO MSGS
    VALIDATE REC
    DISPLAY "[" MSGS "]"
    MOVE 0 TO FL
    MOVE "AXYD" TO REC
    MOVE "*****" TO MSGS
    VALIDATE REC
    DISPLAY "[" MSGS "]"
    STOP RUN.
