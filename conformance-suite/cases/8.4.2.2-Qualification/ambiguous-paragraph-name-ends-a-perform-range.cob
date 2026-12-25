      *>--- conformance-case
      *> id: ambiguous-paragraph-name-ends-a-perform-range
      *> rules: [SR-8.4.2.2.1-6, 2014-SR-8.4.1.1-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb466-ambiguous-procedure-name-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR6 (§2014:8.4.1.1 SR6) exempts a
      *> paragraph-name from qualification where "the section
      *> containing the reference also contains the named paragraph".
      *> S-REF holds no paragraph of the name on the marked line, and
      *> S-ONE and S-TWO each hold one, so rule 6 does not apply and
      *> the reference is ambiguous (§2023:8.4.2.2.3 SR1). The other
      *> references are qualified.
      *> A compiler that takes the first paragraph of the name fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466AMB.
       PROCEDURE DIVISION.
       S-REF SECTION.
       P-REF.
           DISPLAY "START".
           PERFORM DUP-A IN S-TWO.
<<         PERFORM UNIQ-A THRU DUP-B.
           GO TO DUP-B IN S-TWO.
       S-ONE SECTION.
       DUP-A.
           DISPLAY "ONE-A".
       UNIQ-A.
           DISPLAY "ONE-UNIQ".
       DUP-B.
           DISPLAY "ONE-B".
       S-TWO SECTION.
       DUP-A.
           DISPLAY "TWO-A".
       DUP-B.
           DISPLAY "TWO-B".
           STOP RUN.
