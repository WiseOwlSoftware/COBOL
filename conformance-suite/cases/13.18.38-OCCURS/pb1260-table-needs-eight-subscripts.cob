      *>--- conformance-case
      *> id: pb1260-table-needs-eight-subscripts
      *> rules: [2002-SR-13.16.36.2-9, 2014-SR-13.18.38.2-10,
      *>    SR-13.18.38.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1260-table-needs-eight-subscripts-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR10: an OCCURS clause may be subordinate to
      *> a data description entry that contains another OCCURS clause
      *> "as long as the number of subscripts required does not exceed
      *> seven" (§2014:13.18.38.2 SR10 and §2002:13.16.36.2 SR9
      *> likewise). A8 needs eight. No statement refers to it, so no
      *> rule on subscripts is broken. Fails if the program is accepted
      *> with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCEIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 A7 OCCURS 2.
<<               09 A8 PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
