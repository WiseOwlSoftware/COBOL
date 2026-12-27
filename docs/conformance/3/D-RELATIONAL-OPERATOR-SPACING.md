- **D-RELATIONAL-OPERATOR-SPACING — a relational operator written as characters needs no space beside it from COBOL-2002.** `IF A<B`, `IF A= 1`, `IF A NOT=B` and `COMPUTE A=B`
  are accepted at `--std 2002`, `2014` and `2023`. This entry does not speak for COBOL-85, whose own sentence requires the space
  (`§1985:VI.6.3.1.1`: "A space must precede and follow each reserved word comprising the relational operator"; see
  `D-85-OPERATOR-SPACING`). The later texts bear two readings.
  *A separator is required:* "A character-string is delimited by separators." (`§2002:8.3.1`, `§2014:8.3.1`, `§2023:8.3.1`), and `=`, `<`, `>`, `<=` and `>=` are listed
  among the special character words, which are COBOL words and therefore character-strings. Neither `A` nor `<` is then delimited in `A<B`. The compiler directive indicator
  has an explicit exemption, "shall be treated as though it were followed by a space if no space is specified after the indicator" (`§2002:7.2.2 SR5`, `§2014:7.3.2 SR5`,
  `§2023:7.3.3 SR5`), and the relational operators have none.
  *No separator is required:* the three editions state the spacing of each other kind of operator where they define it, and state none for the relational operators in 8.7.5. The
  arithmetic operators "shall be preceded by a space and followed by a space" (`§2002:8.7.1`, `§2014:8.7.1`, `§2023:8.7.1`); `&` and `::` "shall be immediately preceded and
  followed by a separator space" (8.7.3 and 8.7.4 of each). COBOL-2002 dropped the 1985 sentence for the relational operator, and with it "A character-string may only be concatenated with a separator"
  (`§1985:IV.4.2`). The START statement prints the operator itself without a space, 'IS NOT=' (`§2002:14.8.37.2 SR3`, `§2014:14.9.37.2 SR3`, `§2023:14.9.41.3 SR3`).
  This is an argument from silence and not a proof: the operator sentences ask for a space where 8.3.1 would be satisfied by any separator, so they would say something even under the first reading.
  **Determination:** the second reading, at `--std 2002`, `2014` and `2023`. By the order of precedence GnuCOBOL decides between two readings, and GnuCOBOL 3.2.0
  accepts all these forms at `-std=cobol2002` and `-std=cobol2014`. The reading concerns the operators written as characters. An operator word (`EQUAL`, `NOT`) still needs a separator before and after it, since
  letters run together are one word; a hyphen still joins (`A-B` is one word); the arithmetic, concatenation and invocation operators keep their own sentences; and
  a quotation mark beside an operator keeps the rule for opening and closing delimiters (`IF C="Q"` is refused, COBOL2633). <!-- maintainers: Witnessed at the three editions by
  `conformance:wiseowl/cases/8.3.1-General/pb8168_relational_operator_without_spaces`; the refusal at COBOL-85 by
  `conformance:cases/_unassigned/pb5989-relop-char-unspaced-refused-85`. -->
