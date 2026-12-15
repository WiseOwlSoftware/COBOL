      *>--- conformance-case
      *> id: w85_l1_subtract_corr_word_equivalence
      *> rules: [1985-SR-VI.6.26.3-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_subtract_corr_word_equivalence, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.26.3 SR4 "║CORR is an abbreviation for
      *>     CORRESPONDING.║"
      *> ISO §2023:14.9.44.3 SR5 (FORMAT 3) — "The words CORR and
      *> CORRESPONDING are equivalent."
      *> ⛔ THE RULE IS ABOUT THE TWO SPELLINGS, SO THE GOLDEN WRITES
      *> BOTH.  A fixture that spells only one of them cannot
      *> distinguish "CORR and CORRESPONDING are equivalent" from
      *> "only the word I happened to write is implemented", which is
      *> the entire content of SR5; the two statements below are
      *> IDENTICAL apart from the word, and run over two receiving
      *> groups seeded identically, so any difference in the printed
      *> lines is a difference the standard forbids.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULE TEXT.  §2023:14.7.6 pairs
      *> P with P and Q with Q — same data-name, same qualifiers up to
      *> but not including the two group operands, both members
      *> numeric (its rule 3), no OCCURS / REDEFINES / RENAMES.
      *> §2023:14.9.44.4 GR3: "data items in identifier-4 are subtracted
      *> from and stored in corresponding items in identifier-5".
      *> §2023:14.9.44.4 GR5: "The results are the same as if the user had
      *> referred to each pair of corresponding identifiers in
      *> separate SUBTRACT statements."  Hence P: 10 - 03 = 07 and
      *> Q: 20 - 07 = 13, into PIC 9(2) receivers (§2023:14.6.8.2 GR4,
      *> aligned with zero fill) -> 07 and 13 for EACH spelling.
      *> The values are chosen so the two members differ from one
      *> another, so a fixture that matched only the first pair, or
      *> that crossed the pairs, would not print 713.
      *> The receivers are copied to unqualified items before DISPLAY
      *> only to keep the printed line free of qualification syntax;
      *> a PIC 9(2) to PIC 9(2) move is an identity transfer under
      *> §2023:14.6.8.2 GR4 and adds nothing to the derivation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBCORW85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 P PIC 9(2) VALUE 03.
          05 Q PIC 9(2) VALUE 07.
       01 D1.
          05 P PIC 9(2) VALUE 10.
          05 Q PIC 9(2) VALUE 20.
       01 D2.
          05 P PIC 9(2) VALUE 10.
          05 Q PIC 9(2) VALUE 20.
       01 A1 PIC 9(2).
       01 B1 PIC 9(2).
       01 A2 PIC 9(2).
       01 B2 PIC 9(2).
       01  A1-E PIC Z9.
       01  B1-E PIC Z9.
       01  A2-E PIC Z9.
       01  B2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT CORRESPONDING SRC FROM D1.
           SUBTRACT CORR SRC FROM D2.
           MOVE P OF D1 TO A1.
           MOVE Q OF D1 TO B1.
           MOVE P OF D2 TO A2.
           MOVE Q OF D2 TO B2.
           MOVE A1 TO A1-E
           MOVE B1 TO B1-E
           DISPLAY "LONG=" A1-E B1-E
           MOVE A2 TO A2-E
           MOVE B2 TO B2-E
           DISPLAY "SHORT=" A2-E B2-E
           STOP RUN.
