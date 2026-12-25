      *>--- conformance-case
      *> id: add-giving-later-literal-nonnumeric
      *> rules: [SR-14.9.2.3-3, 2014-SR-14.9.2.2-3, 2002-SR-14.8.2.2-3,
      *>    1985-SR-VI.6.6.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_2_2-3-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.3 SR3: "Literal-1 and literal-2 shall be numeric
      *> literals." The marked line is of format 2 (GIVING). Its first
      *> literal-1 is numeric and the second is alphanumeric. Fails if
      *> the first addend of that format alone is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLIT2G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 5 TO 2 GIVING R.
<<         ADD 1 "5" TO 2 GIVING R.
           STOP RUN.
