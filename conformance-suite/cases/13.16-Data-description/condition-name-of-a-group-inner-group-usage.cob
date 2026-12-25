      *>--- conformance-case
      *> id: condition-name-of-a-group-inner-group-usage
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
      *>    1985-GR-VI.5.3.4-2]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the USAGE BINARY clause of an item of the conditional
      *>    group is in the source text"}
      *> control: condition-name-of-a-group-inner-group-usage-ok
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24 c) (§2014:13.16.2 SR24 c), §2002:13.14.2
      *> SR22 c)): a condition-name may not be associated with "An
      *> alphanumeric group containing items with a usage other than
      *> display." The binary item Y stands in H, a group of G. Fails
      *> if only the items immediately subordinate to G are examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<     88  G-COND VALUE "AB".
           05  X PIC X(2) VALUE "CD".
           05  H.
               10  Y PIC 9(4) USAGE BINARY VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
