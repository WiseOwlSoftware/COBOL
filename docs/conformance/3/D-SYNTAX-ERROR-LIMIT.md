- **D-SYNTAX-ERROR-LIMIT — one parse reports its first 20 syntax errors and says when there are more.** §2023:4.2.2
  requires an indication of "violations of the general formats and the explicit syntax rules of standard COBOL" and leaves its
  presentation to the implementor. A source with more than 20 syntax errors is refused with those 20 and one more error,
  **COBOL0314**, at the place of the next one, which says that it and every later syntax error are not shown; a list cut
  short never reads as the whole. The limit counts the parse's syntax errors alone: the violations a token screen finds (a
  separator, a PICTURE character-string, a word) are each reported. GnuCOBOL reports up to 128 errors and announces the cut
  too (`-fmax-errors`); 20 is enough to work from, because the recovery keeps one fault to one report. <!-- maintainers: Witness:
  `conformance:SyntaxErrorReportTests`, `unit:ScreenReportingDriftTests`. -->
