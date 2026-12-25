      *>--- conformance-case
      *> id: same-as-the-group-two-levels-above
      *> rules: [2002-SR-13.16.47.2-3, 2014-SR-13.18.49.2-3,
      *>    SR-13.18.49.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_an_item_of_the_inner_group
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR3: "Neither the description of data-name-1 nor
      *> the description of any data items subordinate to the subject of the
      *> entry shall directly or indirectly contain a SAME AS clause that
      *> references the subject of the entry or any group item to which this
      *> entry is subordinate." (§2002:13.16.47.2 SR3 says it of the
      *> description of data-name-1.)
      *> Data-name-1 of A is G, and the description of G contains A itself,
      *> whose SAME AS clause references G, a group item to which A is
      *> subordinate. H stands between them. Fails if the clause is compared
      *> with the group directly above the entry only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMETWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  H.
               10  X PIC X.
<<             10  A SAME AS G.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
