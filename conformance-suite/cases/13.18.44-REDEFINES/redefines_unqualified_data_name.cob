      *>--- conformance-case
      *> id: redefines_unqualified_data_name
      *> rules: [SR-13.18.44.3-6, 2014-SR-13.18.44.2-6,
      *>    2002-SR-13.16.42.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR6: "Data-name-2 shall not be qualified."
      *> The control of redefines-qualified-data-name: the same program
      *> with the violation removed (data-name-2 is not qualified).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C044.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
           05  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
