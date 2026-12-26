*>--- conformance-case
*> id: inline_invocation_with_arguments_then_ref_mod
*> rules: [2002-GR-8.4.2.1.3-1, 2014-GR-8.4.2.1.3-1, GR-8.4.3.1.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> §2002:8.4.2.1.3 GR1, the order in which the components of an identifier are applied: "e) the inline method
      *> invocation operator applies the literal method-name with optional arguments enclosed in parentheses on the
      *> right to the identifier on the left", and after it "g) a reference modifier applies to the identifier on the
      *> left." So of two groups in parentheses after the method-name the first holds the arguments and the second
      *> modifies the result, and a modifier inside the first group modifies the argument before the method runs.
      *> The later texts have the same rule: §2014:8.4.2.1.3 GR1, §2023:8.4.3.1.4 GR1.
      *> Expected values, DERIVED: DOUBLED gives its argument twice in PIC X(8), JOINED its two arguments one after
      *> the other in PIC X(6).
      *>   A  DOUBLED of ABCD is ABCDABCD; its positions 4 to 6                          -> DAB
      *>   B  JOINED of PQR and STU is PQRSTU; its positions 3 and 4                     -> RS
      *>   C  the argument is positions 5 to 8 of ABCDEFGH, EFGH; DOUBLED gives EFGHEFGH, and its
      *>      positions 3 to 5                                                           -> GHE
      *> WHY EACH LEG FAILS. A compiler that takes one group in parentheses after the method-name refuses the program.
      *> One that applies the modifier to the argument has no position 6 in ABCD (A), and gives another text or
      *> nothing for B and C; one that reads the first group as the modifier has no argument to pass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IIARGRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IIARGRMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE IIARGRMC.
       01 X4 PIC X(4) VALUE "ABCD".
       01 X8 PIC X(8) VALUE "ABCDEFGH".
       01 P3 PIC X(3) VALUE "PQR".
       01 S3 PIC X(3) VALUE "STU".
       01 W3 PIC X(3).
       01 W2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE IIARGRMC "NEW" RETURNING A1.
           MOVE A1 :: "DOUBLED" (X4) (4:3) TO W3.
           DISPLAY "A=" W3 "|".
           MOVE A1 :: "JOINED" (P3 S3) (3:2) TO W2.
           DISPLAY "B=" W2 "|".
           MOVE A1 :: "DOUBLED" (X8 (5:4)) (3:3) TO W3.
           DISPLAY "C=" W3 "|".
           STOP RUN.
       END PROGRAM IIARGRM.

       IDENTIFICATION DIVISION.
       CLASS-ID. IIARGRMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DOUBLED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN PIC X(4).
       01 LK-OUT PIC X(8).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
       MAIN.
           MOVE LK-IN TO LK-OUT (1:4).
           MOVE LK-IN TO LK-OUT (5:4).
       END METHOD DOUBLED.
       METHOD-ID. JOINED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ONE PIC X(3).
       01 LK-TWO PIC X(3).
       01 LK-OUT PIC X(6).
       PROCEDURE DIVISION USING LK-ONE LK-TWO RETURNING LK-OUT.
       MAIN.
           MOVE LK-ONE TO LK-OUT (1:3).
           MOVE LK-TWO TO LK-OUT (4:3).
       END METHOD JOINED.
       END OBJECT.
       END CLASS IIARGRMC.
