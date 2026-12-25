      *>--- conformance-case
      *> id: pb7029-renames-multiple-qualified-85
      *> rules: [1985-SR-VI.5.11.3-1, 1985-SR-VI.5.11.3-3, 1985-SR-VI.5.11.3-7,
      *>    1985-FMT-VI.5.11.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.3 SR1, "Any number of RENAMES entries may be written for a logical record"; SR7,
      *> "The words THROUGH and THRU are equivalent"; SR3, data-name-1 "cannot be used as a qualifier, and
      *> can only be qualified by the names of the associated level 01 ... entries", and neither
      *> data-name-2 nor data-name-3 has an OCCURS clause or is subordinate to an item that has one.
      *> REC holds F1 "AB", F2 "CD", F3 "EF"; REC2 the same field names with "XY", "ZW". Both records
      *> end in a RENAMES entry named SHARED (two entries of one name, so each is qualified by its
      *> record). REC has four more RENAMES entries, with THRU and with THROUGH.
      *> Expected: R-ONE "AB"; R-TWO (F1 OF REC THRU F2 OF REC) "ABCD"; R-THREE (F2 OF REC THROUGH F3 OF REC) "CDEF"; R-ALL "ABCDEF";
      *> SHARED OF REC (F3 OF REC) "EF" and SHARED OF REC2 (F1 OF REC2) "XY"; moving "ZZZZ" to R-TWO
      *> sets F1 and F2 to "ZZ": F1 OF REC reads "ZZ", F2 OF REC reads "ZZ", F3 OF REC is still "EF".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENMULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  F1 PIC X(2) VALUE "AB".
           05  F2 PIC X(2) VALUE "CD".
           05  F3 PIC X(2) VALUE "EF".
       66  R-ONE RENAMES F1 OF REC.
       66  R-TWO RENAMES F1 OF REC THRU F2 OF REC.
       66  R-THREE RENAMES F2 OF REC THROUGH F3 OF REC.
       66  R-ALL RENAMES F1 OF REC THRU F3 OF REC.
       66  SHARED RENAMES F3 OF REC.
       01  REC2.
           05  F1 PIC X(2) VALUE "XY".
           05  F2 PIC X(2) VALUE "ZW".
       66  SHARED RENAMES F1 OF REC2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "R-ONE=" R-ONE.
           DISPLAY "R-TWO=" R-TWO.
           DISPLAY "R-THREE=" R-THREE.
           DISPLAY "R-ALL=" R-ALL.
           DISPLAY "SHARED OF REC=" SHARED OF REC.
           DISPLAY "SHARED OF REC2=" SHARED OF REC2.
           MOVE "ZZZZ" TO R-TWO.
           DISPLAY "F1=" F1 OF REC " F2=" F2 OF REC " F3=" F3 OF REC.
           STOP RUN.
