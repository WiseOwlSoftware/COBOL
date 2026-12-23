      *>--- conformance-case
      *> id: pb7768_order_table_names_an_edition_table
      *> rules: [GR-12.3.7.4-17, DOC-A.1-42]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> "The implementor specifies the allowable content of literal-9"
      *> (§2023:12.3.7.4 GR17): it may name the default table of any
      *> edition (docs/CONFORMANCE.md, DOC-A.1-42), and the name selects
      *> that table at every edition.
      *> Derivation from the DUCET of UCA 3.1.1, which holds the weights
      *> of ISO14651_2002_TABLE1: U+00F8 has the primary 0B53, above o
      *> 0B4B, so "oz" is below it: "<"; ^ *020F is below - *0221: "<".
      *> At 2023 the default table answers ">" to both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7768D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE T02 IS "ISO14651_2002_TABLE1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "O-STROKE "
               FUNCTION STANDARD-COMPARE(N"oz" NX"00F80061" T02).
           DISPLAY "SIGNS "
               FUNCTION STANDARD-COMPARE("a^b" "a-b" T02).
           STOP RUN.
