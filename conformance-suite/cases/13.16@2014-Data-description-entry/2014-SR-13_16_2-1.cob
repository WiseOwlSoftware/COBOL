      *>--- conformance-case
      *> id: 2014-SR-13_16_2-1
      *> rules: [2014-SR-13.16.2-1, 2014-FMT-13.18.33.1,
      *>    2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5, SR-13.18.33.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_16_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.33.2 SR5: "Data description entries in the
      *> working-storage section, local-storage section, and linkage
      *> section shall have level-numbers 66, 77, 88, or 1 through 49."
      *> (§2002:13.16.31.2 SR5 and §2023:13.18.33.3 SR5 say the same.)
      *> The entry has level 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSLV00.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     00  A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
