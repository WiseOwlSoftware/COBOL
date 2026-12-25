      *>--- conformance-case
      *> id: group-usage-national-with-a-usage-clause
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_national_without_usage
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
      *> A USAGE clause is written for the subject of the GROUP-USAGE
      *> NATIONAL entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5G010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  NG GROUP-USAGE NATIONAL USAGE NATIONAL.
           05  A PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
