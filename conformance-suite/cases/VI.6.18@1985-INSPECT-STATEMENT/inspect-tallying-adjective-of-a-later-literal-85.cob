      *>--- conformance-case
      *> id: inspect-tallying-adjective-of-a-later-literal-85
      *> rules: [1985-GR-VI.6.18.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.4 GR10: "The required words ALL and LEADING are
      *> adjectives that apply to each succeeding literal-1 until the
      *> next adjective appears."
      *> Both statements have two adjectives and a last literal without
      *> one of its own, "C", over AABCAC. LEADING "A" counts 2 and
      *> ALL "B" counts 1 in both.
      *> Line 1: "C" follows ALL "B", so it is ALL too and counts 2:
      *> 5. A compiler that gives it LEADING, the first adjective,
      *> counts none, for the first C is not at the first position: 3.
      *> Line 2: "C" follows LEADING "A", so it is LEADING too and
      *> counts none: 3. With ALL, the first adjective: 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSADJ85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC X(6) VALUE "AABCAC".
       01  N   PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       M-P.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR LEADING "A" ALL "B" "C".
           MOVE N TO N-E.
           DISPLAY "LEADING ALL " N-E.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR ALL "B" LEADING "A" "C".
           MOVE N TO N-E.
           DISPLAY "ALL LEADING " N-E.
           STOP RUN.
