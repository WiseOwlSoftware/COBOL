      *>--- conformance-case
      *> id: pb7790-value-all-multichar-report-item
      *> rules: [2002-SR-8.3.1.2.5.2-3, 2014-SR-8.3.1.2.5.2-3,
      *>     SR-8.3.3.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7790_value_all_one_character_edited
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.2 SR3, §2014:8.3.1.2.5.2 SR3 and
      *> §2023:8.3.3.6.3 SR3: "If the length of literal-1 is greater
      *> than one, it is not permitted to be associated with a numeric
      *> or numeric-edited item."
      *> The subject of the entry is the item the literal is associated
      *> with: §2002:13.16.61.2 SR8 and §2014:13.18.63.2 SR8 speak of "a
      *> literal associated with an alphanumeric-edited, numeric-edited,
      *> or national-edited item".
      *> Here the subject is a printable item of a report group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7790I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7790i.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       REPORT SECTION.
       RD  R.
       01  D TYPE DETAIL LINE PLUS 1.
<<         05 COLUMN 1 PIC ZZ99 VALUE ALL "12".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
