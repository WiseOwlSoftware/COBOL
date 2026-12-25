      *>--- conformance-case
      *> id: c13n2-value-p-position
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13n2-value-p-position-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR2: "If the category of the subject of the entry
      *> is numeric, all literals in the VALUE clause shall be numeric and
      *> shall be permissible values within the range indicated by the
      *> PICTURE clause or the USAGE clause. The values specified shall be
      *> representable exactly in the subject of the entry, without
      *> truncation of leading or trailing nonzero digits, except under the
      *> following circumstances" (§2002:13.16.61.2 SR2 states the same and
      *> adds that a position of the symbol P holds zero).
      *> This leg: the value has a nonzero digit in the position of the
      *> picture symbol P (the units position of 99P).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25EC2A87C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC 99P VALUE 125.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
