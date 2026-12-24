      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_11-2
      *> rules: [2002-GR-C.2.1-T1.11, 2014-GR-B.3.1-T1.21]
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
      *> holds one or more characters of the Oriya row. The test
      *> 2002-GR-C_2_1-T1_11-3 holds the refusal, which does not depend
      *> on the set. The rows are ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORIYA1D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-କ PIC X(3) VALUE "ONE".
       01 Xଖ PIC X(3) VALUE "TWO".
       01 X-ର-1 PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
           DISPLAY X-କ
           DISPLAY Xଖ
           DISPLAY X-ର-1
           STOP RUN.
