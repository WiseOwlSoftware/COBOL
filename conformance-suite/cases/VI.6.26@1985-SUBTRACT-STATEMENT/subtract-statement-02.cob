      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_6_26_3-1
      *> rules: [1985-SR-VI.6.26.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.3 SR1 (THE SUBTRACT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC 99 VALUE 3.
       01 C PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT B FROM A GIVING C.
           DISPLAY C.
           EXIT PROGRAM.
       END PROGRAM SUBT.
      *>--- test
      *> id: w85_1985-SR-VI_6_26_3-2-3
      *> rules: [1985-SR-VI.6.26.3-2, 1985-SR-VI.6.26.3-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.26.3 SR2 (THE SUBTRACT STATEMENT): "Each
      *>   literal must be a numeric literal." and SR3: "The
      *>   composite of operands must not contain more than 18
      *>   digits." (a. in format 1 the composite is
      *>   determined by using all of the operands in a given
      *>   statement, b. in format 2 by using all of them
      *>   "excluding the data items that follow the word
      *>   GIVING", c. in format 3 separately for each pair of
      *>   corresponding data items). The legal forms: every
      *>   literal is numeric (1.5, 3, 4, 20) and each
      *>   composite is at most 18 digits: A and B are nine
      *>   digits, so the composite of format 1 is exactly 18
      *>   digits; in format 2 the 18-digit item C follows
      *>   GIVING and is excluded; in format 3 each pair is
      *>   nine digits.
      *> Derivation (the values are those of the arithmetic):
      *>   F1: 987654321 - 123456789 = 864197532. F2: the same
      *>   difference in C, shown in the 18 positions of PIC
      *>   Z(17)9, nine leading zeros replaced by spaces
      *>   (§1985:VI.5.9.4 GR8, the symbol Z: "which will be
      *>   replaced by a space character when the content of
      *>   that character position is a leading zero."): nine
      *>   spaces then 864197532. F3: N1 OF G2 = 987654321 -
      *>   123456789 = 864197532. LIT X: 10.0 - 1.5 = 8.5,
      *>   shown in PIC 99.9 as 08.5. LIT R: 20 - 3 - 4 = 13.
      *> How it can fail: a compiler that rejects a nine-digit
      *>   pair as an over-long composite, rejects a decimal
      *>   numeric literal operand, or computes a wrong
      *>   difference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SUBTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A      PIC 9(9) VALUE 123456789.
       01  B      PIC 9(9) VALUE 987654321.
       01  C      PIC 9(18) VALUE ZERO.
       01  X      PIC 99V9 VALUE 10.0.
       01  R      PIC 99 VALUE ZERO.
       01  G1.
           05  N1 PIC 9(9) VALUE 123456789.
       01  G2.
           05  N1 PIC 9(9) VALUE 987654321.
       01  E9     PIC Z(8)9.
       01  E18    PIC Z(17)9.
       01  E3     PIC 99.9.
       01  E2     PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A FROM B.
           MOVE B TO E9.
           DISPLAY "F1 B=" E9.
           MOVE 987654321 TO B.
           SUBTRACT A FROM B GIVING C.
           MOVE C TO E18.
           DISPLAY "F2 C=" E18.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE N1 OF G2 TO E9.
           DISPLAY "F3 N1=" E9.
           SUBTRACT 1.5 FROM X.
           MOVE X TO E3.
           DISPLAY "LIT X=" E3.
           SUBTRACT 3 4 FROM 20 GIVING R.
           MOVE R TO E2.
           DISPLAY "LIT R=" E2.
           EXIT PROGRAM.
       END PROGRAM W85SUBTR.
      *>--- test
      *> id: 1985-SR-VI_6_26_3-3
      *> rules: [1985-SR-VI.6.26.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.26.3 SR3 (THE SUBTRACT STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0805 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(10) VALUE 1.
       01 B PIC V9(9) VALUE 0.
       01 C PIC 9(10)V9(8) VALUE 5.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A FROM B.
           STOP RUN.
      *>--- test
      *> id: w85_l1_subtract_corr_word_equivalence
      *> rules: [1985-SR-VI.6.26.3-4]
      *> accept: [85]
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
           EXIT PROGRAM.
       END PROGRAM L1SBCORW85.
