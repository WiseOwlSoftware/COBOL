      *>--- conformance-case
      *> id: r85-occurs-key-with-occurs
      *> rules: [1985-SR-VI.5.8.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR11: "The data item identified by data-name-2
      *> must not contain an OCCURS clause except when data-name-2 is
      *> the subject of the entry."
      *> The key K is not the subject T of the entry, and its own entry
      *> contains OCCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
               10  K PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
