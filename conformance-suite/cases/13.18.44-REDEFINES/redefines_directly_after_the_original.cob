      *>--- conformance-case
      *> id: redefines_directly_after_the_original
      *> rules: [SR-13.18.44.3-10, 2014-SR-13.18.44.2-10,
      *>    2002-SR-13.16.42.2-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR10: "The entries giving the new
      *> descriptions of the storage area shall follow the entries
      *> defining the area of data-name-2, without intervening entries
      *> that define new storage areas."
      *> The control of pb2518-redefines-past-intervening-storage: the
      *> same program with the violation removed (no entry defining new
      *> storage stands between the two).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C050.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(2).
           05 B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
