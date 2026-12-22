      *>--- conformance-case
      *> id: pb7866-constant-record-type-locale-picture
      *> rules: [SR-13.18.40.3-32, 2014-SR-13.18.40.2-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7866. "A format 2 PICTURE clause shall not be
      *> specified in a data item described with the CONSTANT RECORD
      *> clause" (2014 13.18.40.2 SR29, 2023 13.18.40.3 SR32). TYPE and
      *> SAME AS act "as though the data description" they name "had
      *> been coded in place" of the clause (2014 13.18.57.3 GR1 and
      *> 13.18.49.3 GR1, 2023 13.18.57.4 GR1 and 13.18.49.4 GR1), so
      *> the item C has the LOCALE picture of T. The control is
      *> pb7866_constant_record_from_type_or_same_as.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7866A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF PIC ZZ9 LOCALE IS US SIZE IS 6.
       01 C CONSTANT RECORD TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
