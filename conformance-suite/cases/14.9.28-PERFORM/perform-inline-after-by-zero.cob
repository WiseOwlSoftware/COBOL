      *>--- conformance-case
      *> id: perform-inline-after-by-zero
      *> rules: [2002-SR-14.8.27.2-7, 2014-SR-14.9.27.2-7,
      *>    SR-14.9.28.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: perform_inline_varying_operands
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR6: "The literal in the BY phrase shall not
      *> be zero." (§2014:14.9.27.2 SR7, §2002:14.8.27.2 SR7.) The rule
      *> stands under FORMATS 1 AND 2; here the PERFORM statement is an
      *> inline one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFINL17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  I PIC 9 VALUE 1.
       01  J PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       01  F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
<<         PERFORM VARYING I FROM 1 UNTIL I > 1 AFTER J FROM 1 BY 0
                   UNTIL J > 3
               CONTINUE
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
