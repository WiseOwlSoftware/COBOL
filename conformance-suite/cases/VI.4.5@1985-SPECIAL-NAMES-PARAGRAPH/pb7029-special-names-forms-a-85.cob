      *>--- conformance-case
      *> id: pb7029-special-names-forms-a-85
      *> rules: [1985-FMT-VI.4.5.2, 2014-FMT-12.3.6.1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): an ALPHABET clause naming STANDARD-2, a CLASS
      *> clause of single literals and DECIMAL-POINT IS COMMA. The implementor-name entries of the
      *> format are not written: an implementor-name is the implementor's (§1985:C.2 item 12).
      *> Expected: "B" and "C" are in the class CL1 of the literals "A" "B" "C" ("B,C IN CL1").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNFORMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-2
           CLASS CL1 "A" "B" "C"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CHR PIC XX VALUE "BC".
       PROCEDURE DIVISION.
       P1.
           IF CHR IS CL1 DISPLAY "B,C IN CL1".
           STOP RUN.
