      *>--- conformance-case
      *> id: redefines_after_the_entry_it_names
      *> rules: [SR-13.18.44.3-10, 2014-SR-13.18.44.2-10,
      *>    2002-SR-13.16.42.2-11, 1985-SR-VI.5.10.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR10: "The entries giving the new
      *> descriptions of the storage area shall follow the entries
      *> defining the area of data-name-2, without intervening entries
      *> that define new storage areas."
      *> The control of redefines-before-the-entry-it-names: the same
      *> program with the violation removed (the entry has no REDEFINES
      *> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C194.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 B PIC X(2).
           05 A PIC X(2).
           05 C PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
