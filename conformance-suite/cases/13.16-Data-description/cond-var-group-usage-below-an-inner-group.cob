      *>--- conformance-case
      *> id: cond-var-group-usage-below-an-inner-group
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24,
      *>    SR-13.16.3-24]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the USAGE BINARY clause of an item of the conditional
      *>    group is in the source text"}
      *> control: cond-var-group-usage-below-an-inner-group-ok
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24 (§2002:13.14.2 SR22, §2014:13.16.2 SR24): a
      *> condition-name may be associated with any entry except "c) An
      *> alphanumeric group containing items with a usage other than
      *> display." The item of usage binary is two levels below the
      *> conditional variable G, in the group H; the items directly
      *> below G are X, of usage display, and H itself. A compiler that
      *> looks only at the items directly below G accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<     88  G-COND VALUE "AB".
           05  X PIC X(2) VALUE "AB".
           05  H.
               10  Y PIC 9(4) USAGE BINARY VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
