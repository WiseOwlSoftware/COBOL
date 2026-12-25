      *>--- conformance-case
      *> id: column-overlap-of-the-third-item
      *> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8, 1985-SR-XIII.3.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: column-overlap-of-the-third-item-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.11.3 SR2: "each printable item defined occupies a
      *> unique sequence of contiguous character positions."
      *> §2023:13.18.14.3 SR8 a) has the rule for items that overlap
      *> each other.
      *> The second item occupies columns 3 to 5; the third begins in
      *> column 5. The first two items comply, and so does the third in
      *> the control, in column 6. Fails if only the first two items of
      *> a print line are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022A.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
           03  COLUMN 3 PIC X(3) VALUE "BBB".
<<         03  COLUMN 5 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
