      *>--- conformance-case
      *> id: data-division-sections-out-of-order-85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: data-division-sections-out-of-order-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.6.3.2.2: the format "defines the order of their
      *> presentation in the source program", and it prints the
      *> WORKING-STORAGE SECTION before the LINKAGE SECTION. The marked
      *> header comes after the LINKAGE SECTION.
      *> A compiler that takes the sections in any order fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDORD.
       DATA DIVISION.
       LINKAGE SECTION.
       01  B PIC 9.
<<     WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
