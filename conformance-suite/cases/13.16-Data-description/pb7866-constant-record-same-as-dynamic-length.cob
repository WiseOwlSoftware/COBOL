      *>--- conformance-case
      *> id: pb7866-constant-record-same-as-dynamic-length
      *> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7866. "The ANY LENGTH, BASED, BLANK WHEN ZERO,
      *> DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses
      *> and validation-clauses shall not be specified in the same data
      *> description entry with the CONSTANT RECORD clause" (2014
      *> 13.16.2 SR13, 2023 13.16.3 SR13). TYPE and SAME AS act "as
      *> though the data description" they name "had been coded in
      *> place" of the clause (2014 13.18.57.3 GR1 and 13.18.49.3 GR1,
      *> 2023 13.18.57.4 GR1 and 13.18.49.4 GR1), so the entry of C has
      *> the DYNAMIC LENGTH clause of the description it names. The
      *> control is pb7866_constant_record_from_type_or_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7866SD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X DYNAMIC LENGTH LIMIT IS 9.
       01 C CONSTANT RECORD SAME AS S.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
