      *>--- conformance-case
      *> id: 1985-SR-XIII_3_17_3-3
      *> rules: [1985-SR-XIII.3.17.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIII_3_17_3-3-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.3 SR3: "When the SIGN clause is included in a
      *> report group description entry, the SEPARATE CHARACTER phrase
      *> must be specified." The SIGN clause has no SEPARATE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RVF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R85RVF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-N PIC S9(3) VALUE 5.
       01  W-K PIC X VALUE "K".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
<<         05  COLUMN 1 PIC S9(3) SIGN LEADING SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
