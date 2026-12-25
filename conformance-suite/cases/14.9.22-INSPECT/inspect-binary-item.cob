      *>--- conformance-case
      *> id: inspect-binary-item
      *> rules: [2002-SR-14.8.21.2-1, 2014-SR-14.9.21.2-1,
      *>    SR-14.9.22.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: inspect_item_of_usage_display
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR1: "Identifier-1 shall reference either an
      *> alphanumeric or national group item or an elementary item
      *> described implicitly or explicitly as usage display or
      *> national." The marked statement inspects an elementary item of
      *> usage binary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9(4) USAGE BINARY VALUE 1213.
       01  N PIC 9 VALUE 0.
       01  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT D TALLYING N FOR ALL "1"
           MOVE N TO E
           DISPLAY E
           STOP RUN.
