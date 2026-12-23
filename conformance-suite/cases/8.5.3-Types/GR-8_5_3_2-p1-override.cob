      *>--- conformance-case
      *> id: GR-8_5_3_2-p1-override
      *> rules: [GR-8.5.3.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.2 (GR-8.5.3.2-p1): "Weakly-typed items have the
      *> characteristics of their corresponding type declarations.
      *> These characteristics cannot be overridden by specifications
      *> on ..."
      *> A superordinate group of a TYPE entry cannot impose SIGN on
      *> the type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N TYPEDEF PIC 999.
       01  G SIGN LEADING SEPARATE.
           05  H.
               10  F TYPE N.
       PROCEDURE DIVISION.
           STOP RUN.
