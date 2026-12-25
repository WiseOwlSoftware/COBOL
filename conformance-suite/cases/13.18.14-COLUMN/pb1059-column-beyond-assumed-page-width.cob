*>--- conformance-case
*> id: pb1059-column-beyond-assumed-page-width
*> rules: [SR-13.18.14.3-6, GR-13.18.39.4-5, 2014-SR-13.18.14.2-6,
*>    2014-GR-13.18.39.3-5, 2002-SR-13.16.14.2-6,
*>    2002-GR-13.16.37.3-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the COLUMN clause shows a
*>    column beyond the width that the PAGE clause gives the page"}
*> control: pb1059-column-beyond-assumed-page-width-control
*> requires: [A.4.11]
*> source-format: free
*>---
      *> kb/Work PB1059 - ISO 13.18.39.4 GR5: "If integer-2 is omitted, a value
      *> of 999 is assumed for the page width."
      *>   cite.py: OK  13.18.39.4 5)  (General rules)
      *> 13.18.14.3 SR6: "Neither integer-1 nor integer-2 shall exceed the page
      *> width."
      *>   cite.py: OK  13.18.14.3 6)  (Syntax rules)
      *> This PAGE clause omits integer-2, so the page width is the assumed 999
      *> and the COLUMN clause's integer-1 of 1000 exceeds it. The width was a
      *> run-time constant with no compile-time reader, so the program
      *> compiled.
      *> The rule is the same from COBOL 2002 on. The control has the item in
      *> columns 998 and 999, the last two of the assumed width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1000 PIC X(2) VALUE "AB".  *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
