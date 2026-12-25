      *>--- conformance-case
      *> id: group-usage-national-over-a-bit-subgroup
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_national_over_a_national_subgroup
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR3: "When the NATIONAL phrase is specified,
      *> USAGE NATIONAL is implied for the subject of the entry. A
      *> USAGE clause shall not be explicitly specified for the subject
      *> of the entry, but USAGE NATIONAL may be implicitly specified.
      *> All elementary items subordinate to the subject of the entry
      *> shall be explicitly or implicitly described as usage national.
      *> Any signed numeric data items shall be described with the SIGN
      *> IS SEPARATE clause. All subordinate group items shall be
      *> explicitly or implicitly described as GROUP-USAGE NATIONAL."
      *> A group below the national group is GROUP-USAGE BIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5G002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
<<         05  S GROUP-USAGE BIT.
               10  B PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
