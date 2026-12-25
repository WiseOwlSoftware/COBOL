      *>--- conformance-case
      *> id: r85-inspect-converting-before-an-identifier
      *> rules: [1985-FMT-VI.6.18.2, 1985-SR-VI.6.18.3-10,
      *>    1985-GR-VI.6.18.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.2, format 4: INSPECT identifier-1 CONVERTING {
      *> identifier-6 | literal-4 } TO { identifier-7 | literal-5 } [ {
      *> BEFORE | AFTER } INITIAL { identifier-4 | literal-2 } ] ...
      *> The operands are identifiers. The characters before the first
      *> C are converted, then those behind the first C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85INCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(6) VALUE "ABCABC".
       01  C PIC X VALUE "C".
       01  F PIC X(2) VALUE "AB".
       01  W PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       P1.
           INSPECT T CONVERTING F TO W BEFORE INITIAL C.
           DISPLAY T.
           MOVE "ABCABC" TO T.
           INSPECT T CONVERTING F TO W AFTER C.
           DISPLAY T.
           STOP RUN.
