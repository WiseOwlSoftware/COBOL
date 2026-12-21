      *>--- conformance-case
      *> id: 2002-GR-D_2_1-1
      *> rules: [2002-GR-D.2.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:D.2.1 GR1: the Latin case mapping of Annex D, by which a
      *> user-defined word's lowercase letters are equivalent to their
      *> uppercase ones. The data-name is declared CASEOK and referenced
      *> as caseok, which only the mapping of the basic letters
      *> (U+0061..U+007A to U+0041..U+005A) makes the same name. The
      *> accented pairs of item 1 are not used: whether the character
      *> set holds them, and how source text encodes them, is the
      *> implementor's (§2002:8.1.2.1 GR4a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CASEMAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CASEOK PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY caseok.
           STOP RUN.
