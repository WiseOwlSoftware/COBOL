---
heading: "## 2. Annex A.3 — processor-dependent language element disposition"
columns: ["A.3 item", "Element", "§", "Disposition", "Note"]
---
Annex A.3 of ISO/IEC 1989:2023 lists the language elements that depend on a specific device or processor capability, and
§2023:4.2.6 asks this statement to say which of them are supported and which are absent. There is one row per item, keyed
`DOC-A.3-<n>`; a note's "item *n*" is an item of A.3 unless it names another list.

* **Claimed**: standard-conforming support is provided.
* **Partial**: a subset is provided. The subset is a standard extension (§2023:4.2.6 "that subset shall be identified as a
  standard extension"), and the note says what is not provided.
* **Not claimed**: the element is absent. It is named at compile time where it is syntactically detectable, by a warning or,
  where an inert reading would change the answer, by an error (§2023:4.2.6: "The implementor is not required to produce
  executable code when unsupported processor-dependent language elements are used").
* **N/A**: the element is a property of a facility that is not supported.

`python scripts/doc_audits.py --check` (`scripts/docchecks/register.py`) holds the section to the list: one row for each of the
46 items and no other.
