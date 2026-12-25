      *>--- conformance-case
      *> id: renames-thru-item-of-the-same-end-flagged
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames_thru_item_of_the_same_beginning
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR11: "The end of the storage area described by
      *> data-name-3 shall follow the end of the storage area described
      *> by data-name-2." The other three editions say the same. B ends
      *> where G ends, and does not follow it. Fails if only an earlier
      *> end is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
<<     66 X1 RENAMES G THRU B.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
