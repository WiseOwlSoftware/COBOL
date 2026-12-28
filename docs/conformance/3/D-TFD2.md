- **D-TFD2 — the date/time format literals are case-SENSITIVE, so the §2023:15.92.4 NOTE's own program does not
  compile (§2023:15.3.1.2).** §2023:15.3.1.2 is normative about case — "four **uppercase** 'Y' characters
  representing the year subfield; two **uppercase** 'M' characters …" — while §2023:15.92.4's NOTE writes `FUNCTION TEST-FORMATTED-DATETIME ("yyyymmdd", A-DATE)` in lowercase. A
  NOTE is not normative, so **Wise Owl COBOL follows §2023:15.3.1.2 and rejects a lowercase format** at compile time (COBOL1631): write the NOTE's
  format as `"YYYYMMDD"`. <!-- maintainers: `DateTimeFormat.Tokenize` matches uppercase only and `DateTimeFormatGrammar` holds uppercase
  literals. Every fixture spells the NOTE's examples in uppercase. -->
