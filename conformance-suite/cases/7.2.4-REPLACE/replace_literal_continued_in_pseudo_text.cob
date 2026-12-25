      *>--- conformance-case
      *> id: replace_literal_continued_in_pseudo_text
      *> rules: [SR-7.2.4.3-8, 2014-SR-7.2.3.2-8, 2002-SR-7.1.3.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR8 (§2014:7.2.3.2 SR8, §2002:7.1.3.2 SR8):
      *> "Character-strings within pseudo-text-1 and pseudo-text-2 may
      *> be continued in accordance with the rules of reference format."
      *> The literal of pseudo-text-1 and that of pseudo-text-2 are each
      *> continued with the floating literal continuation indicator.
      *> A compiler that does not join the parts of pseudo-text-1 finds
      *> no match and shows HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCONT.
       REPLACE =="HEL"-
               "LO"== BY =="WOR"-
               "LD"==.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "HELLO".
           STOP RUN.
