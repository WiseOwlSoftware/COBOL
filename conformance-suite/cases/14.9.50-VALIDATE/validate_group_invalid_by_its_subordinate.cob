*>--- conformance-case
*> id: validate_group_invalid_by_its_subordinate
*> rules: [2002-GR-14.8.46.3-6, 2014-GR-14.9.46.3-6, GR-14.9.50.4-6]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR6 e) (§2014:14.9.46.3 GR6, §2002:14.8.46.3 GR6): "A group data item is considered invalid on
*> format if it has a subordinate item that is invalid on format", and "invalid on content or relation if it has a
*> subordinate item that is invalid for that reason".
*> G1 and G2 have no check of their own; the second item of each has one.
*> Run 1: B holds X where its PICTURE has 9, so B and with it G1 are invalid on format: F. D holds 9, which its CLASS
*> clause does not allow, so D and with it G2 are invalid on content: C. No item of G1 is invalid on content and none of
*> G2 on format: M3 and M4 are initialized to spaces.
*> Run 2: every item is valid, and all four are spaces.
*> A compiler that looks at the group's own indicator alone gives four spaces in run 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALGRSUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 REC.
   05 G1.
      10 A PIC X.
      10 B PIC 9.
   05 G2.
      10 C PIC X.
      10 D PIC X CLASS IS ALPHABETIC.
01 MSGS.
   05 M1 PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR G1.
   05 M2 PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR G2.
   05 M3 PIC X VALIDATE-STATUS "C" WHEN ERROR ON CONTENT FOR G1.
   05 M4 PIC X VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR G2.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AXC9" TO REC
    MOVE "****" TO MSGS
    VALIDATE REC
    DISPLAY "[" MSGS "]"
    MOVE "A1CD" TO REC
    MOVE "****" TO MSGS
    VALIDATE REC
    DISPLAY "[" MSGS "]"
    STOP RUN.
