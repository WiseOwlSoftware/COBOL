      *>--- conformance-case
      *> id: pb7028_user_defined_words_names_85
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.5, 1985-SR-IV.4.2.2.1.1-L2.9,
      *>    1985-SR-IV.4.2.2.1.1-L2.10, 1985-SR-IV.4.2.2.1.1-L2.11,
      *>    1985-SR-IV.4.2.2.1.1-L2.13]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> output-file: {name: pb7028udp.txt, expected: pb7028_user_defined_words_names_85.exp}
      *>---
      *> kb/Work PB7028: five more of the disjoint sets of
      *> user-defined words (§1985:IV.4.2.2.1.1, cite.py: OK):
      *> file-names, paragraph-names, program-names, report-names and
      *> section-names. §1985:IV.4.2.2.1.1 p5 (cite.py: OK): "With the
      *> exception of section-names, paragraph-names, segment-numbers,
      *> and level-numbers, all user-defined words must contain at
      *> least one alphabetic character." So a section-name or
      *> paragraph-name may be made of digits alone, and
      *> §1985:IV.4.2.2.1.1.3 (cite.py: OK) says "Paragraph-names are
      *> equivalent if, and only if, they are composed of the same
      *> sequence of the same number of digits and/or characters."
      *> The program is named PB7028UDP (program-name), writes a
      *> one-line report RPT-1 (report-name) to the file RPF-1
      *> (file-name) and performs paragraphs named by digits alone
      *> (400, 500) inside the sections 100-MAIN and 300 (a digit-led
      *> name and a name of digits alone).
      *> Derivation: the report's one detail line is the VALUE literal
      *> OK at column 1, so the report file holds OK. PERFORM 400
      *> executes only the paragraph 400 (P400) and PERFORM 500 only
      *> 500 (P500), then DONE shows. Paragraph 200 begins the first
      *> section and the sections end at the next section header.
      *> How it can fail: a compiler that refuses a numeric-only
      *> section-name or paragraph-name, reads PERFORM 400 as a
      *> numeric count, or confuses the report-name with the
      *> file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028UDP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF-1 ASSIGN TO "pb7028udp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF-1 REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1 PAGE LIMIT 20.
       01  DETL TYPE DETAIL.
           05  LINE 1.
               10  COLUMN 1 PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       100-MAIN SECTION.
       200.
           OPEN OUTPUT RPF-1.
           INITIATE RPT-1.
           GENERATE DETL.
           TERMINATE RPT-1.
           CLOSE RPF-1.
           PERFORM 400.
           PERFORM 500.
           DISPLAY "DONE".
           STOP RUN.
       300 SECTION.
       400.
           DISPLAY "P400".
       500.
           DISPLAY "P500".
