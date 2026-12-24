*>--- conformance-case
*> id: pb883-sum-rounded-without-column
*> rules: [SR-13.18.54.3-3, GR-13.18.54.4-3, 2014-SR-13.18.54.2-3]
*> flag: {kind: syntax, at: {from: 2014}, why: "the SUM clause writes ROUNDED in an entry that writes no COLUMN clause, which the source text shows"}
*> control: pb883-sum-rounded-without-column-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.54.3 SR3: "The ROUNDED phrase may be specified in the
      *> SUM clause only if the COLUMN clause is specified for the subject
      *> of the entry." (§2014:13.18.54.2 SR3 says the same.)
      *> CF-S has no COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB883N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb883n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99 VALUE 1.55.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 CF-S PIC 9999 SUM WS-A ROUNDED. *> <<
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
