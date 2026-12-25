*>--- conformance-case
*> id: pb110-symbolic-locale-alphabet
*> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16, 2002-SR-12.2.6.2-16,
*>    GR-12.3.7.4-11, 2014-GR-12.3.6.3-7, GR-12.3.7.4-7,
*>    2002-GR-12.2.6.3-7]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "the clause names an alphabet whose ALPHABET clause has the LOCALE phrase"}
*> control: pb110-symbolic-locale-alphabet-control
*> requires: [A.4.9]
*> source-format: free
*>---
      *> ISO 12.3.7.3 SR16 g: "Alphabet-name-3 shall not reference an alphabet specified with the LOCALE phrase."
      *> A LOCALE alphabet defines a collating sequence, not a coded character set (12.3.7.4 GR7 Table 6) - the same
      *> COBOL1669 the class condition's SR2 draws, through the ONE resolver (kb/Work PB110).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110SLA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE
           SYMBOLIC CHARACTERS S1 IS 5 IN LOC. *> <<
       PROCEDURE DIVISION.
           STOP RUN.
