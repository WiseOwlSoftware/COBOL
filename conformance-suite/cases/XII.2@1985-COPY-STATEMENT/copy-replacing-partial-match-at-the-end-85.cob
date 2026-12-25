      *>--- conformance-case
      *> id: copy-replacing-partial-match-at-the-end-85
      *> rules: [1985-GR-XII.2.4-5]
      *> accept: [85]
      *> files: [CPYPART.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR5 b: pseudo-text-1 matches the library text
      *> "if, and only if, the ordered sequence of text words that
      *> forms pseudo-text-1, identifier-1, word-1, or literal-1 is
      *> equal, character for character, to the ordered sequence of
      *> library text words."
      *> The library text is DISPLAY "ONE". Its last text word equals
      *> the first one of the pseudo-text "ONE" "TWO", and no second
      *> one follows it in the library text: no match, and "ONE" is
      *> copied as it is. The literal "TWO" after the COPY statement is
      *> no library text. The two together are the statement DISPLAY
      *> "ONE" "TWO".
      *> Fails if the beginning of a match is taken for a match
      *> (BADTWO), if its words are lost (TWO), or if the comparison
      *> reads on into the text after the COPY statement (BAD).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPARTM.
       PROCEDURE DIVISION.
       P1.
           COPY CPYPART REPLACING =="ONE" "TWO"== BY =="BAD"==.
           "TWO".
           STOP RUN.
