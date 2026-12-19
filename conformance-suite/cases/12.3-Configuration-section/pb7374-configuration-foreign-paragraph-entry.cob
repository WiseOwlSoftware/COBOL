      *>--- conformance-case
      *> id: pb7374-configuration-foreign-paragraph-entry
      *> rules: [FMT-12.3.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7374 - ISO 12.3.2 (1985 VI.4.2) lists the paragraphs of
      *> the configuration section, a closed list. SPECIAL-NAME is not in
      *> it, and DECIMAL-POINT IS COMMA is an entry of that misspelled
      *> paragraph, so the refusal names the header SPECIAL-NAME (COBOL1971,
      *> on its line), not the entry's first word DECIMAL-POINT, which a
      *> reserved word makes the parse layer meet first.
      *> Refused at every edition: the list is closed in each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7374CF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAME.
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "STARTED"
           STOP RUN.
