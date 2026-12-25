      *>--- conformance-case
      *> id: pb7860_extended_floating_across_implied_point
      *> rules: [SR-13.18.40.6-p2, SR-13.18.40.6-p6,
      *>    GR-13.18.40.5-6, GR-13.18.40.4-12, GR-13.18.40.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB7860. The extended editing sign control symbol as a
      *> floating insertion string across an implied decimal point.
      *> 13.18.40.5 GR6 names it among the floating insertion symbols
      *> and "the second way is to represent all of the numeric
      *> character positions by the same insertion symbol", so LLVL is
      *> one string whose first symbol holds no digit and whose others
      *> hold one digit each. Read as a string LL and a fixed L, the
      *> picture printed the sign twice and lost a digit: [-1-].
      *> LLVLL is one string too, not two (13.18.40.3 SR27).
      *>
      *> The sign's characters stand just before the first nonzero digit
      *> or the decimal point position, whichever comes first (GR6 a);
      *> a zero value gives all spaces (GR6 b); a value of the other
      *> sign has spaces in the sign's place (Table 9).
      *> LINE 1 (-1.5), LINE 2 (1.5), LINE 3 (-0.5), LINE 4 (0.5),
      *> LINE 5 (0), LINE 6 (-12.5, truncated in A and B).
      *> C's sign FOR POSITIVE is two characters wide.
      *> LINE 7: the edited item moved to a numeric item gives back the
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7860EX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC LLVL EDITING L FOR NEGATIVE IS "-".
       01  B  PIC LLVLL EDITING L FOR NEGATIVE IS "-".
       01  C  PIC MMVM EDITING M FOR POSITIVE IS "p:".
       01  N1 PIC S99V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -1.5 TO A B C.
           PERFORM SHOW-ALL.
           MOVE 1.5 TO A B C.
           PERFORM SHOW-ALL.
           MOVE -0.5 TO A B C.
           PERFORM SHOW-ALL.
           MOVE 0.5 TO A B C.
           PERFORM SHOW-ALL.
           MOVE 0 TO A B C.
           PERFORM SHOW-ALL.
           MOVE -12.5 TO A B C.
           PERFORM SHOW-ALL.
           MOVE -1.5 TO A.
           MOVE A TO N1.
           IF N1 = -1.5 DISPLAY "A=-1.5" ELSE DISPLAY "A WRONG".
           STOP RUN.
       SHOW-ALL.
           DISPLAY "[" A "][" B "][" C "]".
