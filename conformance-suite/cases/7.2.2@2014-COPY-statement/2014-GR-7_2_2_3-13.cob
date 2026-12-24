      *>--- conformance-case
      *> id: 2014-GR-7_2_2_3-13
      *> rules: [2014-GR-7.2.2.3-13]
      *> files: [cyc1.cpy, cyc2.cpy, nrin.cpy, nrok.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.3 GR13: library text that indirectly copies itself
      *> is refused (COBOL3621, reported in the library text).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       COPY cyc1.
       STOP RUN.
