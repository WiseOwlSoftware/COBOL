- **D-ZERO-RECORD-NAME — a record-name after a READ of a zero-length record** (row `2002-GR-8.5.4-4`).
  §2002:8.5.4 lists among the zero-length items *"A logical record that has been specified using the variable-length or the fixed- or-variable-length format of the RECORD clause in which the number of characters positions is zero"*, and does not say
  whether a reference to the record-name is a reference to that logical record. **WiseOwl COBOL's determination:** it is not. The
  zero-length item is the current record, which READ INTO and RETURN INTO send (§2002:13.16.41.3 GR16 is the rule that names it) and
  WRITE, REWRITE and RELEASE release. A record-name is the data item its record description describes: `01 R PIC X(5)` has five positions, so
  its minimum length is not zero and the definition's first condition, *"a data item whose minimum length is zero"*, excludes it. After the READ
  its positions are undefined, as those beyond any short record are (§2002:14.8.29.3 GR3), and DISPLAY transfers five characters, FUNCTION LENGTH gives 5.
  A record description whose own minimum is zero, such as a group that holds only an OCCURS DEPENDING ON table, is a zero-length item by the
  definition's other items. **Rejected reading:** a record-name that takes the length of the record last read; the text gives no rule for when
  a store into the record area would end that state, and gives a record of one to four bytes no such shortening either. The rule reads the same at
  2014 and 2023 (§2023:8.5.4 GR5). Witnessed by
  `conformance:cases/8.5@2002-Data-description-and-representation/pb7682_record_name_after_zero_length_record`.
