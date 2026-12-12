      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_4_2_2_2_1_1
      *> rules: [1985-FMT-IV.4.2.2.2.1.1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.2.2.2.1.1 (Nonnumeric Literals). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NNLIT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ABC 123".
           EXIT PROGRAM.
       END PROGRAM NNLIT.
      *>--- test
      *> id: pb5160-apostrophe-literal-85
      *> rules: [1985-FMT-IV.4.2.2.2.1.1, 1985-SR-IV.4.2.1-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5160 - §1985:IV.4.2.2.2.1: "A nonnumeric literal is a
      *> character-string delimited at the beginning and at the end by
      *> the separator quotation mark" (cite.py --check OK), and
      *> §1985:IV.4.2.1 SR5: "The punctuation character quotation mark
      *> is a separator" (cite.py --check OK) - the one literal
      *> separator; the apostrophe is in no 1985 separator rule. The
      *> apostrophe became a quotation symbol in COBOL-2002 (§2002:F.2
      *> item 3, "Apostrophe as quotation symbol"). So 'HI' below is no
      *> 1985 literal and is refused at 85 with COBOL0900, the
      *> introduction gate. It fails when the lexer delimits a literal
      *> by the apostrophe at every edition: the program then ran and
      *> displayed HI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5160AP85.
       PROCEDURE DIVISION.
       P1.
           DISPLAY 'HI'.
           STOP RUN.
