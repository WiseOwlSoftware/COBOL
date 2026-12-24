- **D-PERFORM-IMPLICIT-POP-ALL — Exception-checking PERFORM — the implicit POP ALL and the END-PERFORM line's reference format (§2023:14.9.28.4 GR14, the
  spec states the order, not the line)**: "Immediately preceding the END PERFORM phrase, there is an implicit POP ALL",
  and ALL includes SOURCE FORMAT (§2023:7.3.22.4 GR2). A reference format is a property of a physical LINE (§2023:6.5), so the
  op is a boundary between lines: **pinned choice: the restored format governs the line that holds END-PERFORM itself**
  (the phrase is text following the POP, and §2023:7.3.24.3 GR1 makes a format govern "the source text … following the
  directive"), and the implicit PUSH takes effect after the line that ends imperative-statement-1. A handler may thus
  switch format and write END-PERFORM in the layout of the format it started in. A line that holds no END-PERFORM
  in the format the handler specified (a comment there, text past margin R) may hold the phrase in the format saved, and the
  rule is circular for it: the phrase restores the format that makes it one. **Pinned choice:** the line is what the
  format in force makes of it wherever the program is legal so, and otherwise the last such line of the sentence for which it is legal is
  the phrase (`DESIGN-frontend-grammar.md`). The phrase may be written by a REPLACE statement or a REPLACING phrase.
