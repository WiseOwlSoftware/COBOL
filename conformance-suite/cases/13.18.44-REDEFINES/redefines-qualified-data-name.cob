      *>--- conformance-case
      *> id: redefines-qualified-data-name
      *> rules: [SR-13.18.44.3-6, 2014-SR-13.18.44.2-6,
      *>    2002-SR-13.16.42.2-7, 1985-SR-VI.5.10.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_unqualified_data_name
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR6: "Data-name-2 shall not be qualified."
      *> Data-name-2 is qualified by the name of its group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R006.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
<<         05  B REDEFINES A OF G PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
