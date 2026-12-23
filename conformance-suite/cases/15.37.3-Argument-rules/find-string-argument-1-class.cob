*>--- conformance-case
*> id: find-string-argument-1-class
*> rules: [AR-15.37.3-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:15.37.3 AR1: "Argument-1 shall be a data item or literal of class alphabetic, alphanumeric, or national."
*> The refused side: a class numeric and a class boolean argument-1 (COBOL1627). FIND-STRING exists only at 2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC26FSCL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N9 PIC 9(3) VALUE 123.
01 B4 PIC 1(4) VALUE B"1010".
01 T PIC 9(3).
PROCEDURE DIVISION.
M.
  MOVE FUNCTION FIND-STRING (N9 "2") TO T.
  MOVE FUNCTION FIND-STRING (B4 "1") TO T.
  STOP RUN.
