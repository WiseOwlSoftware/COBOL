- **D-EXCEPTION-STATUS-LONG-NAME — EXCEPTION-STATUS returns the first 31 characters of a longer exception-name.** In
  COBOL-2023 a word may have 63 characters, and so may a user-defined exception-name (`EC-USER-...`), but the function returns
  "A 31-character, left-justified, alphanumeric character string that is the exception-name" (§2023:15.33.3 RV1), and a longer
  name does not fit. Wise Owl COBOL keeps the length of 31, which receiving items are declared for, returns the leading
  characters, and warns when a program names a longer exception (COBOL1636). Names that differ only after the 31st character
  are different conditions for USE, WHEN and RAISE; the function alone cannot tell them apart.
  <!--maintainers: Pinned by
  `conformance:wiseowl/cases/15.33-EXCEPTION-STATUS-function/exception-name-longer-than-the-status`. -->
