      *>--- conformance-case
      *> id: renames-second-entry-after-another-record-control
      *> rules: [2002-SR-13.16.43.2-2, 2014-SR-13.18.45.2-2,
      *>    SR-13.18.45.3-2, 1985-SR-VI.5.11.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of renames-second-entry-after-another-record: both
      *> RENAMES entries follow the last entry of REC1, the record they
      *> refer to.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M901RNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
           05  A2 PIC XX VALUE "CD".
       66  RN1 RENAMES A1.
       66  RN2 RENAMES A2.
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY RN1.
           DISPLAY RN2.
           STOP RUN.
