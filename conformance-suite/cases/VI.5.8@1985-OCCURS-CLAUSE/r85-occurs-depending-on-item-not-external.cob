      *>--- conformance-case
      *> id: r85-occurs-depending-on-item-not-external
      *> rules: [1985-SR-VI.5.8.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR8: "If the OCCURS clause is specified in a
      *> data description entry included in a record description entry
      *> containing the EXTERNAL clause, data-name-1, if specified,
      *> must reference a data item possessing the external attribute
      *> which is described in the same Data Division."
      *> N does not possess the external attribute.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  E EXTERNAL.
           05  T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
