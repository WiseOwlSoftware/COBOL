      *>--- conformance-case
      *> id: add-1985-operand-lists-ok
      *> rules: [1985-SR-VI.6.6.3-1, 2002-SR-14.8.2.2-2,
      *>    2014-SR-14.9.2.2-2, SR-14.9.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:14.8.2.2 SR2 (§2014:14.9.2.2 SR2, §2023:14.9.2.3 SR2):
      *> "Identifier-1 and identifier-2 shall reference a numeric data
      *> item."
      *> §1985:VI.6.6.3 SR1: "In formats 1 and 2, each identifier must
      *> refer to an elementary numeric item, except that in format 2
      *> each identifier following the word GIVING must refer to either
      *> an elementary numeric item or an elementary numeric edited
      *> item."
      *> The control of the tests whose second operand is of another
      *> category: four statements with lists of operands the rule
      *> permits. N is 1, M 2 and R 4. 4 + 1 + 2 is 7; 1 + 2 is 3;
      *> 3 + 1 is 4 and 2 + 1 is 3; 3 + 1 is 4, in R and in E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11ADOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 1.
       01  M PIC 9(3) VALUE 2.
       01  R PIC 9(4) VALUE 4.
       01  E PIC ZZ9 VALUE "  0".
       01  X PIC X(4) VALUE "0000".
       01  RE PIC ZZZ9.
       01  ME PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD N M TO R.
           PERFORM SHOW-P.
           ADD N TO M GIVING R.
           PERFORM SHOW-P.
           ADD N TO R M.
           PERFORM SHOW-P.
           ADD M N GIVING R E.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE R TO RE.
           MOVE M TO ME.
           DISPLAY RE " " ME " " E.
