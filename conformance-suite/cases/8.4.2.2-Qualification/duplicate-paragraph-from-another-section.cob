      *>--- conformance-case
      *> id: duplicate-paragraph-from-another-section
      *> rules: [SR-8.4.2.2.3-7, 2014-SR-8.4.1.1.2-7,
      *>    2002-SR-8.4.1.1.2-5, 1985-SR-IV.4.3.8.1-L2.6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: duplicate-paragraph-from-another-section-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.3 SR7 (§2014:8.4.1.1.2 SR7, §2002:8.4.1.1.2 SR5):
      *> "If explicitly referenced, a paragraph-name shall not be
      *> duplicated within a section." The reference stands in another
      *> section and is qualified by the section that holds the name
      *> twice.
      *> Fails if a compiler takes the first DUP-P of S-ONE, because it
      *> looks for the duplicate at unqualified references alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPPARA.
       PROCEDURE DIVISION.
       S-MAIN SECTION.
       P-REF.
<<         PERFORM DUP-P OF S-ONE.
           STOP RUN.
       S-ONE SECTION.
       DUP-P.
           DISPLAY "FIRST".
       DUP-P.
           DISPLAY "SECOND".
