      *>--- conformance-case
      *> id: value-signed-literal-unsigned-report-item
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-literal-fits-report-item-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR3 and §2014:13.18.63.2 SR3: "If a signed
      *> numeric literal is specified, the subject of the entry shall
      *> be a signed numeric data item." §2023:13.18.63.3 SR3 adds the
      *> numeric-edited item with a representation of a sign. The rule
      *> is one of all formats. The literal is +5, which the PICTURE
      *> clause can hold, so only its sign is wrong.
      *> Here format 4: the printable item has no sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VC4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VC4.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "12".
           05  COLUMN 4 PIC N(3) VALUE N"ABC".
           05  COLUMN 12 PIC ZZ9 USAGE DISPLAY VALUE "  1".
<<         05  COLUMN 20 PIC 9 VALUE +5.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
