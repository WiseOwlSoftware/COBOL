      *>--- conformance-case
      *> id: same-as-cycle-through-a-third-entry
      *> rules: [SR-13.18.49.3-3, 2014-SR-13.18.49.2-3,
      *>    2002-SR-13.16.47.2-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "A1, B1 and C1, each of whose SAME AS clauses leads back to it through the other two"}
      *> control: same_as_chain_of_three_entries
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR3: "Neither the description of data-name-1
      *> nor the description of any data items subordinate to the
      *> subject of the entry shall directly or indirectly contain a
      *> SAME AS clause that references the subject of the entry or any
      *> group item to which this entry is subordinate."
      *> The description of C1 names A1, whose description reaches C1
      *> again only indirectly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N011.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 A1 SAME AS B1.
<<     01 B1 SAME AS C1.
<<     01 C1 SAME AS A1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
