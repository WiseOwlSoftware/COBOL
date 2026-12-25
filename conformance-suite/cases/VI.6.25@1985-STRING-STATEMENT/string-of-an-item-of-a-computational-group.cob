      *>--- conformance-case
      *> id: string-of-an-item-of-a-computational-group
      *> rules: [1985-SR-VI.6.25.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: string-of-an-item-of-a-computational-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.3 SR2: "all identifiers, except identifier-4, must
      *> be described implicitly or explicitly as USAGE IS DISPLAY."
      *> C1 has no USAGE clause of its own. Its group is described as
      *> COMPUTATIONAL, which applies to each elementary item of the group
      *> (§1985:VI.5.14.4 GR1). Fails if only the entry of C1 is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGCO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       01  C COMPUTATIONAL.
           05  C1 PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         STRING C1 DELIMITED BY SIZE INTO R.
           DISPLAY R.
           STOP RUN.
