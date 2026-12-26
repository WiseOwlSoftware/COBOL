      *>--- conformance-case
      *> id: inspect_item_of_usage_display
      *> rules: [2002-SR-14.8.21.2-1, 2014-SR-14.9.21.2-1,
      *>    SR-14.9.22.3-1, 1985-SR-VI.6.18.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of inspect-binary-item: the item is of usage display
      *> (§2023:14.9.22.3 SR1). 1213 has two 1s.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC 9(4) USAGE DISPLAY VALUE 1213.
       01  N PIC 9 VALUE 0.
       01  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT D TALLYING N FOR ALL "1"
           MOVE N TO E
           DISPLAY E
           STOP RUN.
