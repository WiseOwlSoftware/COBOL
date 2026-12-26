      *>--- conformance-case
      *> id: report-item-picture-out-of-order
      *> rules: [GR-13.15.4-2, 2014-GR-13.15.3-2, 2002-GR-13.13.3-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule of
      *>    the clause, which the general rule applies to the entry"}
      *> control: report-item-picture-in-order
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.4 GR2: the PICTURE clause of a report group
      *> description entry is the clause of a data description entry
      *> and "shall obey the syntax rules and general rules defined for
      *> each clause" (§2014:13.15.3 GR2, §2002:13.13.3 GR2). In the
      *> table of the "order of precedence of symbols in a Format 1
      *> picture character-string" (§2023:13.18.40.6) the symbol 9 may
      *> not precede the symbol Z. Fails if a character-string is
      *> checked in data description entries only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12PICT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M12PICT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 123.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  TYPE DE LINE PLUS 1.
<<         03  COLUMN 1 PIC 9Z9 SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
