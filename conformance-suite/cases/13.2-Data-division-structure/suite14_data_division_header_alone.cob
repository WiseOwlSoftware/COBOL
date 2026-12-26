      *>--- conformance-case
      *> id: suite14_data_division_header_alone
      *> rules: [FMT-13.2.1, 2014-FMT-13.2.1, 2002-FMT-13.1.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.2.1 (§2014:13.2.1 the same): every section of the
      *> data division is optional, so the header may stand alone.
      *> Fails if it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ADDH.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NO SECTION"
           STOP RUN.
