*>--- conformance-case
*> id: pb7989-lower-case-pointer-argument
*> rules: [AR-15.57.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.57.3 AR1: argument-1 "shall be of class alphabetic, alphanumeric, or national". One diagnostic (the class); a
      *> pointer has no character positions, so the length clause of the rule is no finding.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LOWER-CASE(P)
           STOP RUN.
