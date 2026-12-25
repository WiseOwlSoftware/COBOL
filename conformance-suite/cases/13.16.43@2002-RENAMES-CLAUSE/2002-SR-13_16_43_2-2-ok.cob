      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-2-ok
      *> rules: [2002-SR-13.16.43.2-2, 2014-SR-13.18.45.2-2,
      *>    SR-13.18.45.3-2, 1985-SR-VI.5.11.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-13_16_43_2-2: RN follows the last
      *> entry of REC1, the record it refers to.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTESTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
           05  A2 PIC XX VALUE "CD".
       66  RN RENAMES A1 THRU A2.
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY RN.
           STOP RUN.
