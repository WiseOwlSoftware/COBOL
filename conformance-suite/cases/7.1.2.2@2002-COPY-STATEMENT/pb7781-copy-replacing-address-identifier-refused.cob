      *>--- conformance-case
      *> id: pb7781-copy-replacing-address-identifier-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> files: [PB7781E.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9, the same words) -
      *> "Text-1 and text-2 shall be one of the following
      *> formats of identifiers: function-identifier,
      *> qualified-data-name-with-subscripts, reference-modification,
      *> qualified-linage-counter, or qualified-report-counter"
      *> ADDRESS OF G is an address-identifier (format 9 of
      *> §2002:8.4.2.1.1).
      *> The words of the operand show it, with no declaration known, so
      *> the COPY statement is refused (kb/Work PB7781). ==pseudo-text==
      *> has no such rule: see pb7781_copy_replacing_identifier_formats.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB7781E REPLACING
             ADDRESS OF G
             BY G.
           STOP RUN.
