      *>--- conformance-case
      *> id: pb1221-line-prefix-not-printed
      *> rules: [FMT-13.18.35.2, SR-13.18.35.3-2, 2014-FMT-13.18.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB1221, PB7608. ISO/IEC 1989:2023 13.18.35.2 Format 1
      *> (the PDF diagram rendered) prints the LINE clause's keyword
      *> prefix as the three-way brace {LINE NUMBER IS | LINE NUMBERS ARE
      *> | LINES ARE} (cite.py: OK 13.18.35.2 "NUMBERS"). NUMBER pairs
      *> only with IS and NUMBERS only with ARE, so LINE NUMBER ARE is in
      *> no alternative and the parser refuses it (COBOL0001), as it
      *> refuses LINE NUMBERS IS. 13.18.35.3 SR2 ("LINE and LINES are
      *> synonyms", cite.py: OK 13.18.35.3 2)) lets LINES stand for LINE
      *> (5.3.2: synonyms "may be written interchangeably") but changes
      *> no other word of the brace, so LINES NUMBER ARE is refused too.
      *> The positive twin is
      *> conformance:cases/13.18.35-LINE/pb7608-report-synonym-spellings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221NL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1221nl.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE NUMBER ARE PLUS 1.
             03 COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
