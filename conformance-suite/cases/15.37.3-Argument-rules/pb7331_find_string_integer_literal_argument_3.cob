*>--- conformance-case
*> id: pb7331_find_string_integer_literal_argument_3
*> rules: [AR-15.37.3-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> PB7331 - ISO §2023:15.37.3 AR3: "argument-3 shall be an integer data item or integer literal"; an integer literal has
      *> no decimal point (§2023:8.3.3.3.2), and the integer literals 0 and 1 are legal. §2023:15.37.4 RV2: "argument-3 represents
      *> the number of matches to ignore before determining the character position that shall be returned". "bc" occurs in
      *> "abcabc" at positions 2 and 5: ignoring 0 matches returns 2, ignoring 1 returns 5, ignoring 2 finds none and RV3
      *> returns zero. A compiler that refuses an integer literal or counts argument-3 as a start position fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7331OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION FIND-STRING("abcabc" "bc" 0) TO N
           DISPLAY "SKIP0=" N
           MOVE FUNCTION FIND-STRING("abcabc" "bc" 1) TO N
           DISPLAY "SKIP1=" N
           MOVE FUNCTION FIND-STRING("abcabc" "bc" 2) TO N
           DISPLAY "SKIP2=" N
           STOP RUN.
