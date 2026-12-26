      *>--- conformance-case
      *> id: e85-copy-replacing-comparison-starts-again
      *> rules: [1985-GR-XII.2.4-5]
      *> accept: [85]
      *> files: [CPYRST85.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR5, the comparison of COPY REPLACING.
      *> Line 1, d: with no match "the leftmost library text word is
      *> copied into the source program. The next successive library
      *> text word is then considered as the leftmost library text
      *> word". The library text is "ONE" "ONE" "TWO". The operand
      *> "ONE" "TWO" fails at the second "ONE", one word is copied, and
      *> the operand matches at the second "ONE": ONEAB. If the two
      *> words compared are both stepped over: ONEONETWO.
      *> Line 2, e: after a match "The comparison cycle starts again
      *> with the first pseudo-text-1, identifier-1, word-1, or
      *> literal-1 specified in the REPLACING phrase." W-B matches the
      *> last operand, and the W-A behind it the operand before: 21. If
      *> the cycle goes on with the operand after the one that matched,
      *> W-A stays: 2A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85CPYRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  W-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYRST85 REPLACING
               =="ONE" "TWO"== BY =="AB"==
               W-A BY "1"
               W-B BY "2".
           STOP RUN.
