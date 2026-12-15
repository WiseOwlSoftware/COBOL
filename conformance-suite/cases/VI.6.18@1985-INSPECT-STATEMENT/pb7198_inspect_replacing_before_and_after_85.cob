      *>--- conformance-case
      *> id: pb7198_inspect_replacing_before_and_after_85
      *> rules: [1985-FMT-VI.6.18.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7198: format 3 of the INSPECT statement
      *> (§1985:VI.6.18.2) allows, after each BY operand of its
      *> REPLACING phrase, both a BEFORE and an AFTER phrase.
      *> §1985:VI.6.18.3 SR4 (cite.py: OK): "No more than one BEFORE
      *> phrase and one AFTER phrase can be specified for any one ALL,
      *> LEADING, CHARACTERS, FIRST, or CONVERTING phrase." The two
      *> statements write the pair after ALL ... BY and after
      *> CHARACTERS BY, in the order AFTER then BEFORE and in the order
      *> BEFORE then AFTER.
      *> Rules (cite.py: OK): §1985:VI.6.18.4 GR8b "If the BEFORE
      *> phrase is specified, the associated literal-1 or the implied
      *> operand of the CHARACTERS phrase participates only in those
      *> comparison cycles which involve that portion of the content of
      *> the data item referenced by identifier-1 from its leftmost
      *> character position up to, but not including, the first
      *> occurrence of literal-2"; GR8c "If the AFTER phrase is
      *> specified, the associated literal-1 or the implied operand of
      *> the CHARACTERS phrase participates only in those comparison
      *> cycles which involve that portion of the content of the data
      *> item referenced by identifier-1 from the character position
      *> immediately to the right of the rightmost character position
      *> of the first occurrence of literal-2"; GR17 "A format 3
      *> INSPECT statement is interpreted and executed as though two
      *> successive INSPECT statements ... had been written".
      *> Derivation. S1 = AABAACDAA (positions 1 to 9; the first B is
      *> position 3, the first D position 7). Tallying ALL "A" over the
      *> whole item counts positions 1, 2, 4, 5, 8, 9: 6. The
      *> replacement of ALL "A" BY "X" is confined to the positions
      *> after the B and before the D, 4 to 6, where the A's are at 4
      *> and 5: AABXXCDAA. S2 is the same text; tallying CHARACTERS
      *> counts all 9; replacing CHARACTERS BY "*" in positions 4 to 6
      *> gives AAB***DAA, the B and the D themselves being outside the
      *> region.
      *> The third statement repeats the pair "literal BY literal" under
      *> one ALL (§1985:VI.6.18.4 GR14, cite.py: OK: "The required
      *> words ALL, LEADING, and FIRST are adjectives that apply to
      *> each succeeding BY phrase until the next adjective appears."):
      *> in S3 = ABCABC the A's (2 of them, tallied) become X and the
      *> C's become Z, the comparison cycle taking the two literals in
      *> turn (GR7a, GR7b): XBZXBZ.
      *> How it can fail: a compiler that applies only one of the two
      *> phrases, counts the tally inside the region, or drops the
      *> second BY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7198IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC X(9) VALUE "AABAACDAA".
       01  S2 PIC X(9) VALUE "AABAACDAA".
       01  N1 PIC 9 VALUE 0.
       01  N2 PIC 9 VALUE 0.
       01  S3 PIC X(6) VALUE "ABCABC".
       01  N3 PIC 9 VALUE 0.
       01  X1 PIC X.
       01  X2 PIC X.
       01  X3 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT S1 TALLYING N1 FOR ALL "A"
               REPLACING ALL "A" BY "X"
                   AFTER INITIAL "B" BEFORE INITIAL "D".
           MOVE N1 TO X1.
           DISPLAY "A " X1 " " S1.
           INSPECT S2 TALLYING N2 FOR CHARACTERS
               REPLACING CHARACTERS BY "*"
                   BEFORE INITIAL "D" AFTER INITIAL "B".
           MOVE N2 TO X2.
           DISPLAY "B " X2 " " S2.
           INSPECT S3 TALLYING N3 FOR ALL "A"
               REPLACING ALL "A" BY "X" "C" BY "Z".
           MOVE N3 TO X3.
           DISPLAY "C " X3 " " S3.
           STOP RUN.
