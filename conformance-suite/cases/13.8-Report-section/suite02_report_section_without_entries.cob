      *>--- conformance-case
      *> id: suite02_report_section_without_entries
      *> rules: [FMT-13.8.2, 2002-FMT-13.7.1, 2014-FMT-13.2.1,
      *>    FMT-13.2.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.8.2 (§2002:13.7.1): the entries of the report
      *> section are in brackets, so the header may stand alone. A
      *> compiler that asks for an RD entry refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RSN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "RAN".
       REPORT SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W
           STOP RUN.
