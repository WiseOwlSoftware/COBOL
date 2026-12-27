- **D-INS4 — an INSPECT CONVERTING from-set, to-set or delimiter in the storage of identifier-1 (§2023:14.9.22.4 GR21,
  §2014:14.9.21.3 GR21,
  Annex A.2 item 21 f) in both editions).** §2023:14.9.22.4 GR21: "If identifier-4, identifier-6, or identifier-7 occupies the same
  storage area as identifier-1, the result of the execution of this statement is undefined"; §2023:A.2 item 21 f): "the CONVERTING identifier, TO identifier, AFTER identifier, or BEFORE identifier occupies the same
  storage area as the INSPECT identifier". **Determination:** as D-INS3 — the sets and the delimiters are
  the values at the start of the statement, a repeated from-set character maps by its first occurrence (GR23)), and the one store at
  the end is the only write (`CONVERTING X5 TO "WXYZ"` over `ABCA` gives `WXYW`). GnuCOBOL 3.2 gives the same results. <!-- maintainers: Pinned by `conformance:cases/14.9.22-INSPECT/pb1907_inspect_converting_overlap`, and at 2002 by `conformance:wiseowl/cases/14.8.21@2002-INSPECT-STATEMENT/g2-inspect-converting-overlap`. -->
