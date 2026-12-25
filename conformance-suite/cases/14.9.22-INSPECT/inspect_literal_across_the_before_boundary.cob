      *>--- conformance-case
      *> id: inspect_literal_across_the_before_boundary
      *> rules: [GR-14.9.22.4-9, 2014-GR-14.9.21.3-9,
      *>    2002-GR-14.8.21.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.3 GR9 b) (§2023:14.9.22.4 GR9, §2002:14.8.21.3
      *> GR8): with BEFORE literal-1 "participates
      *> only in those comparison cycles" that involve the portion of
      *> the item up to, but not including, the first occurrence of
      *> literal-2.
      *> XXABAB: BA is first at position 4, so the portion is XXA. The
      *> AB at 3 begins in it and ends past it, the AB at 5 is outside:
      *> no match, 0, and nothing is replaced.
      *> ABXABA: BA is first at 5, the portion is ABXA. The AB at 1 is
      *> in it, the AB at 4 ends past it: 1, and one is replaced.
      *> Fails if only the first position of a match is compared with
      *> the boundary (1 and 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSBNDA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(6) VALUE "XXABAB".
       01  T PIC X(6) VALUE "ABXABA".
       01  N PIC 9 VALUE 0.
       01  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S TALLYING N FOR ALL "AB" BEFORE INITIAL "BA".
           MOVE N TO E.
           DISPLAY "S " E.
           INSPECT S REPLACING ALL "AB" BY "**" BEFORE INITIAL "BA".
           DISPLAY "S " S.
           MOVE 0 TO N.
           INSPECT T TALLYING N FOR ALL "AB" BEFORE INITIAL "BA".
           MOVE N TO E.
           DISPLAY "T " E.
           INSPECT T REPLACING ALL "AB" BY "**" BEFORE INITIAL "BA".
           DISPLAY "T " T.
           STOP RUN.
