      *>--- conformance-case
      *> id: typedef-own-type-clause-refers-back
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: typedef-own-type-clause-refers-back-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR2 (§2014:13.18.58.2 SR2): "The
      *> description of the subject of the entry, including its subordinate items,
      *> shall not contain a TYPE clause that directly or indirectly
      *> references this type definition." The TYPE clauses stand in
      *> the entries of the types themselves: T is a U and U is a T.
      *> Fails if only the subordinate items are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDOWNTY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF TYPE U.
<<     01  U TYPEDEF TYPE T.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
