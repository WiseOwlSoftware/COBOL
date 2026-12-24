      *>--- conformance-case
      *> id: suite23_content_validation_values
      *> rules: [SR-13.18.63.3-36, GR-13.18.63.4-28, GR-13.18.63.4-29]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR36 gives the content validation entries
      *> SR10 (boolean literals for F), SR13 (literals of the category
      *> of the group for G), SR17 (VALUE or VALUES), SR26 (the first
      *> literal of a range is less, in REV "C" is less than "A"),
      *> SR28 (THROUGH or THRU) and SR31 (an alphabet for the range).
      *> §2023:13.18.63.4 GR28: the entries with VALID of one item
      *> allow the union of their sets: A allows 1 to 5, 10, and 20
      *> to 25. GR29: those with INVALID forbid the union: B forbids
      *> C, B, A and X.
      *> Each line shows the indicator on content of A, B, F and G: N
      *> without an error, E with one.
      *>   3  D 01 AC   NNNN     15 B 11 AB   EEEE
      *>   10 Z 10 AC   NNNN     26 X 00 AB   EEEE
      *>   22 D 01 AC   NNNN     0  A 11 AB   EEEE
      *> Fails if a form is refused, one entry replaces the other, or
      *> a value is on the wrong side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VCON.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC 99.
               88  VALUES 1 THRU 5 10 ARE VALID.
               88  VALUE 20 THROUGH 25 IS VALID.
           05  B PIC X.
               88  VALUES "C" THRU "A" IN REV ARE INVALID.
               88  VALUE "X" INVALID.
           05  F PIC 1(2).
               88  VALUES B"01" B"10" VALID.
           05  G.
               88  VALUE "AB" IS INVALID.
               10  G-1 PIC X.
               10  G-2 PIC X.
       01  ST.
           05  S-A PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR A
               VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR A.
           05  S-B PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR B
               VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR B.
           05  S-F PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F
               VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR F.
           05  S-G PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR G
               VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR G.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 3 TO A. MOVE "D" TO B. MOVE B"01" TO F.
           MOVE "AC" TO G.
           PERFORM CHECK-P.
           MOVE 10 TO A. MOVE "Z" TO B. MOVE B"10" TO F.
           PERFORM CHECK-P.
           MOVE 22 TO A. MOVE "D" TO B. MOVE B"01" TO F.
           PERFORM CHECK-P.
           MOVE 15 TO A. MOVE "B" TO B. MOVE B"11" TO F.
           MOVE "AB" TO G.
           PERFORM CHECK-P.
           MOVE 26 TO A. MOVE "X" TO B. MOVE B"00" TO F.
           PERFORM CHECK-P.
           MOVE 0 TO A. MOVE "A" TO B. MOVE B"11" TO F.
           PERFORM CHECK-P.
           STOP RUN.
       CHECK-P.
           MOVE SPACES TO ST.
           VALIDATE R.
           DISPLAY ST.
