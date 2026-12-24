      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_24-2
      *> rules: [2002-GR-C.2.1-T1.24, 2014-GR-B.3.1-T1.56]
      *> accept: [2002, 2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.2.1 GR4a: "A character in Annex C is included in the
      *> set of extended letters if it exists in the
      *> implementor-defined compile-time coded character set". WiseOwl
      *> COBOL's set is ISO/IEC 10646
      *> (docs/conformance/10/2002-DOC-B.1-23.md), so every character
      *> of the row is a letter of user-defined words. Each data-name
      *> holds one or more characters of the Hangul row. The test
      *> 2002-GR-C_2_1-T1_24-3 holds the refusal, which does not depend
      *> on the set. The rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANGUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X가Y PIC 9 VALUE 0.
       01 X힣Y PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY X가Y.
           DISPLAY X힣Y.
           STOP RUN.
