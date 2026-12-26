      *>--- conformance-case
      *> id: e85-copy-debugging-line-before-the-delimiter
      *> rules: [1985-GR-XII.2.4-7]
      *> accept: [85]
      *> files: [CPYDBO85.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR7: "A debugging line is specified within
      *> pseudo-text if the debugging line begins in the source program
      *> after the opening pseudo-text delimiter but before the matching
      *> closing pseudo-text delimiter."
      *> The debugging line of the COPY statement begins before the
      *> opening delimiter of pseudo-text-2, which stands on it, so it
      *> is not specified within pseudo-text-2. The COPY statement
      *> begins on a source line and the replaced XX stands on one, so
      *> by GR9 ("only those text words that are specified on debugging
      *> lines where the debugging line is within pseudo-text-2 appear
      *> on debugging lines in the resultant program") QQ stands on a
      *> source line. The program has no WITH DEBUGGING MODE clause,
      *> and debugging lines become comment lines only "After all COPY
      *> and REPLACE statements have been processed" (§1985:VI.7.3).
      *> Expected: [Q].
      *> Fails if every word of pseudo-text-2 that stands on a line
      *> with the character D is put on a debugging line: QQ is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85CPYDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  QQ PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYDBO85 REPLACING ==XX== BY
      D        ==QQ==.
           STOP RUN.
