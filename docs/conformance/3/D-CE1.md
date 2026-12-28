- **D-CE1 — where a FREE-form comment-entry ends**. The
  comment-entry paragraphs (AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY) are COBOL-85's,
  removed by COBOL-2002, the edition that introduced free form, and REMARKS is in none of the editions (§1985:VI.3.2.1.1), so no edition of the standard says where a free-form comment-entry ends: it is accepted only at
  `--std 85 --source-format free` (Wise Owl's free form at 85; REMARKS not even there) and under `--permissive`. **Determination (the standard is silent, so GnuCOBOL decides):** GnuCOBOL 3.2's
  `-free` reading. Inside an IDENTIFICATION DIVISION, a line whose FIRST word is one of those paragraph words opens the
  paragraph, its period optional, and the entry is the rest of that line; the next line is program text again. GnuCOBOL
  3.2 measured: `AUTHOR. Pat O'Brien.`, `AUTHOR Pat O'Brien.` and `SECURITY. J. Smith.` are accepted, the paragraph
  word part-way along a line is not a header, and a second line of entry text is refused. **Effect:** the §2023:6.5 logical
  conversion writes the header line as `AUTHOR. .`
  and discards the entry, exactly as it does in fixed form with a COBOL-85 entry that runs to the next Area-A
  word, so no character of a comment-entry is read as program text in either format: an apostrophe in a name is no unclosed literal
  (COBOL5563), and a comma with no space after it is no misplaced separator (COBOL2631). The division a line stands in
  carries over from each SOURCE FORMAT segment to the next in either format. <!-- maintainers: `FreeFormConverter`, `DivisionCursor`. Pinned by
  `conformance:wiseowl/cases/6.5-Logical-conversion/pb3245_free_comment_entry_is_commentary`,
  `conformance:wiseowl/cases/6.5-Logical-conversion/pb3245-free-comment-entry-ends-at-line-end`,
  `conformance:cases/6.5-Logical-conversion/pb3245_free_segment_hands_on_its_division` and
  `unit:ReferenceFormatLogicalConversionTests.FreeFormCommentEntry_IsTheRestOfItsHeaderLine_AndIsDiscarded`. -->
  **Fixed form is not that determination**: in COBOL-85's own reference format the header is "A reserved
  word, followed by the separator period" (§1985:III), the format prints each paragraph's period and gives it "the
  status of a required word" (§1985:IV.2.1.6), so a fixed-form header with no separator period after its word is COBOL7166 at
  the word (the paragraph is still written `AUTHOR. .`, so the compiler reads on), and "The continuation of the comment-entry by the
  use of the hyphen in the indicator area is not permitted" (§1985:VI.3.2.1.2 SR1, and §1985:VI.3.4.3 SR1 for DATE-COMPILED), so a
  line of the entry with a hyphen in the indicator area is COBOL7165 and is still discarded with the entry; the entry may take
  further lines instead. Both hold also for a paragraph whose division is
  decided late (D-CE2). <!-- maintainers: `CommentEntryHeader`, `CommentEntryOf` and `ConvertCommentEntryCandidate`. --> Free form has no indicator area and keeps D-CE1's optional period.
