*>--- conformance-case
*> id: pb7470-page-footing-without-page-limit
*> rules: [SR-13.18.57.3-12, 2014-SR-13.18.57.2-12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7470 - ISO 13.18.57.3 SR12: "PAGE HEADING and PAGE FOOTING and
      *> the OR PAGE phrase are allowed only if a PAGE clause that defines the
      *> page limit is specified in the report description entry." The RD below
      *> has no PAGE clause, so the page footing is refused, and the message names
      *> the report group's type in COBOL words, TYPE PAGE FOOTING, which PF
      *> abbreviates. It printed the compiler's own name for it, "TYPE PageFooting".
      *> Asked from 2002: at 85 the relative first LINE of a page footing breaks
      *> XIII.3.15.3 SR9 as well, and an absolute one breaks SR5 in a report with
      *> no pages (the PAGE HEADING twin at 85 is pb5789-page-heading-without-page-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7470PF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB7470PF.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 PF9 TYPE PF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "PF9".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
