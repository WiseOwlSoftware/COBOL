      *>--- conformance-case
      *> id: add-1985-format-2-second-giving-alphanumeric
      *> rules: [1985-SR-VI.6.6.3-1,
      *>    2002-SR-14.8.2.2-4, 2014-SR-14.9.2.2-4,
      *>    SR-14.9.2.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: add-1985-operand-lists-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR1: "In formats 1 and 2, each identifier must
      *> refer to an elementary numeric item, except that in format 2
      *> each identifier following the word GIVING must refer to either
      *> an elementary numeric item or an elementary numeric edited
      *> item."
      *> The second item after GIVING is alphanumeric, the first is
      *> numeric. Fails if only the first of the list is checked.
      *> §2023:14.9.2.3 SR4: "Identifier-3 shall reference a numeric data
      *> item or a numeric-edited data item." (§2014:14.9.2.2 and
      *> §2002:14.8.2.2 likewise.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A11ADF4.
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
<<         ADD M N GIVING R X.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE R TO RE.
           MOVE M TO ME.
           DISPLAY RE " " ME " " E.
