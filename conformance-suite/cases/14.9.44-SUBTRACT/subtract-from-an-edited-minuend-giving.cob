      *>--- conformance-case
      *> id: subtract-from-an-edited-minuend-giving
      *> rules: [SR-14.9.44.3-2, 2014-SR-14.9.40.2-2,
      *>    2002-SR-14.8.40.2-2, 1985-SR-VI.6.26.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-from-an-edited-minuend-giving-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR2: "Identifier-1 and identifier-2 shall
      *> reference numeric data items." (The 2014 and 2002 SUBTRACT
      *> statements state the same.) §1985:VI.6.26.3 SR1: "Each
      *> identifier must refer to a numeric elementary item", except
      *> that "In format 2, each identifier following the word GIVING"
      *> may be numeric edited. The numeric-edited item of the marked
      *> statement is the minuend, before GIVING. Fails if numeric
      *> edited is allowed for every identifier of the statement with
      *> GIVING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBEDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 5.
       01  NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N TO NE.
<<         SUBTRACT 1 FROM NE GIVING N.
           DISPLAY NE.
           STOP RUN.
