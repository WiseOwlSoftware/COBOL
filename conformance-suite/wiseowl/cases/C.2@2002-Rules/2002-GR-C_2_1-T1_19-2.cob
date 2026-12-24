      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_19-2
      *> rules: [2002-GR-C.2.1-T1.19, 2014-GR-B.3.1-T1.41]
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
      *> holds one or more characters of the Georgian row. The test
      *> 2002-GR-C_2_1-T1_19-3 holds the refusal, which does not depend
      *> on the set. The rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEORG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XႠY PIC 9 VALUE 0.
       01 XჅY PIC 9 VALUE 1.
       01 XაY PIC 9 VALUE 2.
       01 XჶY PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY XႠY.
           DISPLAY XჅY.
           DISPLAY XაY.
           DISPLAY XჶY.
           STOP RUN.
