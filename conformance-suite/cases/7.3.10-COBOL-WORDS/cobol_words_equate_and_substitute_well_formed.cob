      *>--- conformance-case
      *> id: cobol_words_equate_and_substitute_well_formed
      *> rules: [SR-7.3.10.3-3, SR-7.3.10.3-4, FMT-7.3.10.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.3 SR3 and SR4: REMOVAL and REWIND are reserved
      *> words; ZQX and ZQY are not reserved, and each could be a
      *> data-name.
      *> The control of 4 flagged tests.
       >>COBOL-WORDS EQUATE "REMOVAL" WITH "ZQX"
       >>COBOL-WORDS SUBSTITUTE "REWIND" BY "ZQY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWES.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
