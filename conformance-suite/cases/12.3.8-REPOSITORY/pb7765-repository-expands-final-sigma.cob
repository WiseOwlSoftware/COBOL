      *>--- conformance-case
      *> id: pb7765-repository-expands-final-sigma
      *> rules: [SR-12.3.8.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Two specifications of one class whose USING names differ in ς
      *> (U+03C2) and σ (U+03C3) only. At 2023 those are two letters
      *> (Annex C.2 has no pair of U+03C2, §2023:E.2 item 14), so they
      *> name two classes and "all the specifications for that name
      *> shall be identical" (§2023:12.3.8.3 SR1) is violated. At 2002
      *> and 2014 the case mapping pairs them and the two CLASS-IDs are
      *> one name. An identical repeat is
      *> pb1017_repository_identical_repeats.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7765-ς-B.
       END CLASS PB7765-ς-B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7765-σ-B.
       END CLASS PB7765-σ-B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB7765H USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       END CLASS PB7765H.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7765R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7765-ς-B
           CLASS PB7765-σ-B
           CLASS PB7765H
           CLASS PB7765HB EXPANDS PB7765H USING PB7765-ς-B
           CLASS PB7765HB EXPANDS PB7765H USING PB7765-σ-B.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7765R.
