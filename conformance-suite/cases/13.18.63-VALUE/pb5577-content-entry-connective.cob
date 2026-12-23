      *>--- conformance-case
      *> id: pb5577-content-entry-connective
      *> rules: [SR-13.18.63.3-39, 2014-SR-13.18.63.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR39 (ISO/IEC 1989:2002 §13.16.61.2 SR29):
      *> "If the word VALUE is specified, the word IS may be specified. If
      *> the word VALUES is specified, the word ARE may be specified." A
      *> content-validation entry written VALUE ... ARE VALID pairs VALUE
      *> with ARE, which the format does not print: COBOL2177.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUE 1 THRU 50 ARE VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
