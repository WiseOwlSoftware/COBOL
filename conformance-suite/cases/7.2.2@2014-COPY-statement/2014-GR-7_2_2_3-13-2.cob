      *>--- conformance-case
      *> id: 2014-GR-7_2_2_3-13-2
      *> rules: [2014-GR-7.2.2.3-13]
      *> files: [nrin.cpy, nrok.cpy, nrout.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.3 GR13: without REPLACING, nested library text may
      *> hold no COPY with a REPLACING phrase (COBOL1640, reported in
      *> the library text).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       COPY nrout.
       STOP RUN.
