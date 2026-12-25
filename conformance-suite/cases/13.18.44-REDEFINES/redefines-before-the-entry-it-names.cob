      *>--- conformance-case
      *> id: redefines-before-the-entry-it-names
      *> rules: [SR-13.18.44.3-10, 2014-SR-13.18.44.2-10,
      *>    2002-SR-13.16.42.2-11, 1985-SR-VI.5.10.3-11]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_after_the_entry_it_names
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR10: "The entries giving the new
      *> descriptions of the storage area shall follow the entries
      *> defining the area of data-name-2, without intervening entries
      *> that define new storage areas."
      *> The new description of the storage area stands before the
      *> entry of data-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N005.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
<<         05 B REDEFINES A PIC X(2).
           05 A PIC X(2).
           05 C PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
