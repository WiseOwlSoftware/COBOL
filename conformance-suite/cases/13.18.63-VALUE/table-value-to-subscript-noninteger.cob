      *>--- conformance-case
      *> id: table-value-to-subscript-noninteger
      *> rules: [SR-13.18.63.3-19, 2014-SR-13.18.63.2-16,
      *>    2002-SR-13.16.61.2-15]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: table-value-to-subscript-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR19: "Subscript-1 and subscript-2 shall be
      *> integer numeric literals" (§2014:13.18.63.2 SR16 and
      *> §2002:13.16.61.2 SR15 likewise). Subscript-1 complies;
      *> subscript-2 is a literal that is not an integer.
      *> Fails if the program is accepted with no diagnostic at the
      *> marked entry, as by a compiler that looks at subscript-1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VTOSUBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 A.
<<        05 E PIC X OCCURS 4 VALUE "A" FROM (1) TO (2.5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (2)
           STOP RUN.
