      *>--- conformance-case
      *> id: GR-15_3_3_2-p2
      *> rules: [GR-15.3.3.2-p2, 2014-GR-15.3.1.2.1.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.3.2 p2 (§2014:15.3.1.2.1.2 p2 the same): the format
      *> contains "at least one lowercase 's' character representing a
      *> digit in the decimal fraction portion of the seconds subfield".
      *> The format of the program ends at its decimal separator, and
      *> WiseOwl COBOL refuses it. No other compiler has to: the rule is
      *> no syntax rule, and for such an element "it is left to the
      *> implementor's discretion to determine what is syntactically
      *> distinguishable" (§2023:4.2.2, §2014:3.2.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(12).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss." 1) TO R
           STOP RUN.
