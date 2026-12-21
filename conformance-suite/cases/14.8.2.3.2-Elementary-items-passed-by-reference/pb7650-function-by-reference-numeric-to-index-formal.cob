      *>--- conformance-case
      *> id: pb7650-function-by-reference-numeric-to-index-formal
      *> rules: [GR-14.8.2.3.2-L2.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.2: "If neither the formal parameter nor the
      *> argument is of class message-tag, object, or pointer, the
      *> conformance rules are the following", and rule 2 for "a
      *> function": the definitions shall have the same ALIGN, BLANK
      *> WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE
      *> clauses (§2002:14.7.1.2.1 rule 2 at 2002). The formal F is an
      *> index data item, which none of the three classes names, and
      *> the argument N is PIC 9 USAGE DISPLAY: a refusal at 2002, 2014
      *> and 2023. A compiler that exempts an index formal from rule 2
      *> accepts it and fails (kb/Work PB7650).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7650G.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F USAGE INDEX.
       01 R PIC 9.
       PROCEDURE DIVISION USING BY REFERENCE F RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB7650G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7650M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7650G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION PB7650G (N)
           STOP RUN.
       END PROGRAM PB7650M.
