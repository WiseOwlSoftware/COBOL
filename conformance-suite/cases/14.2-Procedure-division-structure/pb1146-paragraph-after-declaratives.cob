      *>--- conformance-case
      *> id: pb1146-paragraph-after-declaratives
      *> rules: [2002-SR-14.3-p1, 2014-SR-14.4-p1, SR-14.4.1-p1,
      *>    FMT-14.2.1, 2014-FMT-14.2.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1146-paragraph-after-declaratives-control
      *> source-format: fixed
      *>---
      *> §2023:14.4.1 (§2014:14.4 and §2002:14.3 likewise): "If one
      *> paragraph is in a section, all paragraphs shall be in
      *> sections."
      *> ERR-P is in a section of the declaratives and P1 is in none.
      *> The format with DECLARATIVES has sections alone after END
      *> DECLARATIVES, so the line breaks that format too (kb/Work
      *> PB1146). Fails if the check looks at the nondeclarative portion
      *> alone, where no section stands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1146NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       ERR-P.
           DISPLAY "IN THE DECLARATIVES".
       END DECLARATIVES.
<<     P1.
           DISPLAY "AFTER THE DECLARATIVES".
           STOP RUN.
