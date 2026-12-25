      *>--- conformance-case
      *> id: assign-using-national-item-indexed
      *> rules: [SR-12.4.5.2-7, 2014-SR-12.4.4.2-7, 2002-SR-12.3.4.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: assign_using_in_the_other_formats
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR7 (§2014:12.4.4.2 SR7 and §2002:12.3.4.2 SR7
      *> the same), under ALL FORMATS: "Data-name-1 shall reference an
      *> alphanumeric data item". The entry of an indexed file names
      *> WS-N, a national item. A compiler that checks the item only in
      *> the entry of a sequential file accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGNATI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F ASSIGN USING WS-N
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(3).
          05 F-D PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(12).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
