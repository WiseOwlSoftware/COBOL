      *>--- conformance-case
      *> id: pb5577-validate-varying-defined-elsewhere
      *> rules: [SR-13.18.64.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.64.3 SR2 (§2002:13.16.62.2 SR2): "Data-name-1
      *> shall not be defined elsewhere in the source element, except
      *> as data-name-1 in another VARYING clause of an entry not
      *> subordinate to the subject of the current entry." X is a
      *> data-name of the program, and J is data-name-1 of the VARYING
      *> clause of ROW, which SUB is subordinate to: COBOL9097 for
      *> each. ROW2's J is legal: ROW2 is not subordinate to ROW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577V2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X         PIC 9.
       01  REC.
           05  ROW   OCCURS 2 VARYING J.
               10  SUB OCCURS 2 VARYING J X.
                   15  S PIC 9.
           05  ROW2  OCCURS 2 VARYING J.
               10  T PIC 9.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
