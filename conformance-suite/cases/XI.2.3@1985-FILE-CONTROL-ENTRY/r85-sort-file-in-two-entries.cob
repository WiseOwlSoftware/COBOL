      *>--- conformance-case
      *> id: r85-sort-file-in-two-entries
      *> rules: [1985-SR-XI.2.3.3-1,
      *>    2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "two
      *>    file control entries have the file-name SRT"}
      *> control: r85-sort-file-in-two-entries-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.3.3 SR1: "Each sort or merge file described in the
      *> Data Division must be specified only once in the FILE-CONTROL
      *> paragraph." The sort file SRT is the subject of two file
      *> control entries.
      *> From 2002 the rule stands under ALL FORMATS: "A given
      *> file-name may be specified in only one SELECT clause within a
      *> factory, function, object, or program" (§2023:12.4.5.2 SR2,
      *> §2014:12.4.4.2 SR2 and §2002:12.3.4.2 SR2 the same).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85YAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT SRT ASSIGN TO "R85YAF1.TMP".
<<         SELECT SRT ASSIGN TO "R85YAF2.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
