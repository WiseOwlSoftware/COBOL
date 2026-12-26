      *>--- conformance-case
      *> id: content-entry-two-levels-below-a-group-entry
      *> rules: [SR-13.18.63.3-36]
      *> flag: {kind: syntax, at: {from: 2023},
      *>    why: "the VALUE clauses of the group and of the item below it are written in the record"}
      *> control: content-entry-two-levels-below-a-group-entry-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR36, for format 5: "Syntax rules 10, 11, 13,
      *> 17, 26, 27, 28, 29, 30, and 31 above apply." SR13, second
      *> sentence: "The VALUE clause shall not be specified at subordinate
      *> levels within this group." X is two levels below G, whose entry
      *> has the VALID phrase; H between them has none. The marked entry
      *> has the INVALID phrase and a condition-name, and it is an entry
      *> of format 5 all the same. The entry of Z is legal: Z is not
      *> subordinate to G. Fails if a compiler looks at the items directly
      *> below the group only, or takes an entry with a condition-name for
      *> one of format 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVG2L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  G.
               88  VALUE "CDEF" IS VALID.
               10  H.
                   15  X PIC X(2) VALUE "CD".
<<                     88  X-BAD VALUES "AB" "BA" ARE INVALID.
                   15  Y PIC X(2) VALUE "EF".
           05  Z PIC X(2) VALUE "GH".
               88  VALUE "HG" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X-BAD
               DISPLAY "BAD"
           ELSE
               DISPLAY X "/" Y "/" Z
           END-IF
           STOP RUN.
