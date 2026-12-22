- **D-NATIONAL-GROUP-TO-NUMERIC-EDITED — a national group item moved to a numeric-edited item is edited (§2023:14.9.25.4 GR6;
  §2014:14.9.24.3 GR6; §2002:14.8.24.3 GR4)**: "When a national group item is referenced in a MOVE statement, no editing or
  de-editing takes place." For a national-edited receiver the sentence has a result, which WiseOwl COBOL gives (kb/Work
  PB7721): the group's characters are aligned and space-filled by GR6 a), and no insertion character is stored. For a
  numeric-edited receiver it has none. GR6 d) takes the group "as if the sending operand were an unsigned integer" and aligns
  it "by decimal point", and the only form a value has in a numeric-edited item is the one its PICTURE's editing rules give
  (§2023:13.18.40.5.4), so a transfer without editing would leave the positions of the insertion, suppression and sign symbols
  with no content the standard names, and an item whose content its own description does not admit. **WiseOwl COBOL performs
  the store as for any other national sender, edited.** (Rejected: storing the unedited digits left-aligned, for which no
  rule gives the alignment; refusing the statement, which no syntax rule forbids.) The edition does not matter: the sentence
  is the same from COBOL-2002, where the national group begins.
