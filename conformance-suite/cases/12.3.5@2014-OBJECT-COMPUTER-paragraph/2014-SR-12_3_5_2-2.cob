      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-2
      *> rules: [2014-SR-12.3.5.2-2, 2002-SR-12.2.5.2-2,
      *>    SR-12.3.6.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_2_5_2-2
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.2 SR2 (§2002:12.2.5.2 SR2, §2023:12.3.6.3 SR2):
      *> "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence."
      *> ANU-A is declared without a FOR phrase, so it defines an
      *> alphanumeric sequence, and the marked clause names it FOR
      *> NATIONAL. A compiler that does not check the class of the
      *> alphabet of that phrase accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19PCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE FOR NATIONAL IS ANU-A.
       SPECIAL-NAMES.
           ALPHABET ANU-A IS "B" "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RUN"
           STOP RUN.
