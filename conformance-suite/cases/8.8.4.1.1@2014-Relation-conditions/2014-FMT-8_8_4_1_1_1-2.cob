      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_1_1-2
      *> rules: [2002-FMT-8.8.4.1.1.1, 2014-FMT-8.8.4.1.1.1,
      *>    FMT-8.8.4.2.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-FMT-8_8_4_1_1_1-2-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.2 (§2002:8.8.4.1.1.1, §2014:8.8.4.1.1.1):
      *> format 2 of the relation condition, whose operands are
      *> boolean expressions, has only the operators EQUAL, = and,
      *> from 2014, <>. The marked relation has two boolean items and
      *> the operator >, so no format allows it. Fails if every
      *> relational operator is taken between booleans.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA PIC 1(4) VALUE B"1010".
       01  BB PIC 1(4) VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF BA > BB
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
