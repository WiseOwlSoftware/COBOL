*>--- conformance-case
*> id: suite14_corresponding_incompatible_after_all
*> rules: [GR-14.9.2.4-6, 2014-GR-14.9.2.3-6, GR-14.7.6-p6,
*>    2014-GR-14.7.5-p6, 2002-GR-14.6.5-p6]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
      *> With CORRESPONDING, EC-DATA-INCOMPATIBLE is set to exist after
      *> all of the implied statements are completed (§2023:14.7.6, last
      *> paragraph; §2014:14.7.5).
      *> A of G1 holds "0Q1", which is not numeric; B and C are. Both
      *> statements still store B and C, and the condition is raised
      *> once. The result stored in A is undefined (§2023:14.6.13.2 GR2),
      *> so it is not shown.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CRIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(3).
          05 B PIC 9(3).
          05 C PIC 9(3).
       01 X1 REDEFINES G1 PIC X(9).
       01 G2.
          05 A PIC 9(5).
          05 B PIC 9(5).
          05 C PIC 9(5).
       01 G3.
          05 A PIC 9(5).
          05 B PIC 9(5).
          05 C PIC 9(5).
01  A-E1 PIC ZZZZ9.
01  B-E1 PIC ZZZZ9.
01  C-E1 PIC ZZZZ9.
01  A-E2 PIC ZZZZ9.
01  B-E2 PIC ZZZZ9.
01  C-E2 PIC ZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE ZERO TO A OF G2 B OF G2 C OF G2.
           MOVE ZERO TO A OF G3 B OF G3 C OF G3.
           MOVE "0Q1002003" TO X1.
           DISPLAY "L1 ADD CORRESPONDING".
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE B OF G2 TO B-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "   B2=" B-E1 " C2=" C-E1.
           MOVE ZERO TO A OF G2.
           DISPLAY "L2 MOVE CORRESPONDING".
           MOVE CORRESPONDING G1 TO G3.
           MOVE A OF G3 TO A-E2
           MOVE B OF G3 TO B-E2
           MOVE C OF G3 TO C-E2
           DISPLAY "   B3=" B-E2 " C3=" C-E2.
           DISPLAY "L3 all pairs compatible".
           MOVE "001002003" TO X1.
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE B OF G2 TO B-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "   A2=" A-E1 " B2=" B-E1 " C2=" C-E1.
           STOP RUN.
