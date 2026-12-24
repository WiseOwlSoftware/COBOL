      *>--- conformance-case
      *> id: dr3_class_of_zero_length_name_in_repository
      *> rules: [SR-12.3.8.3-6, GR-12.3.8.4-6, SR-11.3.3-1,
      *>    2014-SR-12.3.7.2-6, 2014-GR-12.3.7.3-6,
      *>    2014-SR-11.3.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> files: [dr3_class_zero_length_lib.cbl]
      *> build: ["dr3_class_zero_length_lib.cbl > D3ZLB",
      *>    "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. The library's class is declared
      *> D3ZCW AS "": §2023:11.3.3 SR1 (§2014:11.3.2 SR1) refuses
      *> a figurative constant as the literal of a CLASS-ID
      *> paragraph, and not a zero-length literal, which every
      *> other paragraph with an AS phrase refuses too.
      *>
      *> A class-specifier cannot write that literal
      *> (§2023:12.3.8.3 SR2, §2014:12.3.7.2 SR2), so the word is
      *> the one way to name the class: SR6 asks for information
      *> "in the external repository for the class class-name-1",
      *> which the library holds. Determination D-R3 step 2.
      *>
      *> DERIVATION.
      *>
      *>   FACTORY  INVOKE D3ZCW runs its factory method.
      *>   SPOKEN   the reference typed D3ZCW holds its object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3ZM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3ZCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE D3ZCW.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE D3ZCW "SAY"
           INVOKE D3ZCW "NEW" RETURNING O
           INVOKE O "SPEAK"
           STOP RUN.
       END PROGRAM D3ZM.
