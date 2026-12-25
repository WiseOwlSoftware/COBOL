      *>--- conformance-case
      *> id: renames_thru_item_of_the_same_beginning
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8,
      *>    1985-GR-VI.5.11.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of renames-thru-item-of-the-same-end-flagged.
      *> §2023:13.18.45.3 SR11: "The beginning of the storage area
      *> described by data-name-3 shall not precede the beginning of the
      *> storage area described by data-name-2." G begins where A begins,
      *> which does not precede it, and ends after A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENBEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
       66 X1 RENAMES A THRU G.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY X1
           STOP RUN.
