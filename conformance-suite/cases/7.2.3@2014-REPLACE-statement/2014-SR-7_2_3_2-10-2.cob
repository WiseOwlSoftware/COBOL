      *>--- conformance-case
      *> id: 2014-SR-7_2_3_2-10-2
      *> rules: [2014-SR-7.2.3.2-10, SR-7.2.4.3-10, 2002-SR-7.1.3.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_leading_without_a_directive
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR10 (§2014:7.2.3.2 SR10, §2002:7.1.3.2 SR11):
      *> "Compiler directive lines shall not be specified within
      *> pseudo-text-1, pseudo-text-2, partial-word-1, or
      *> partial-word-2." The marked line stands in partial-word-1.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB-VAL PIC X(3) VALUE "ONE".
       01 CD-VAL PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       REPLACE LEADING ==
<<     >>DEFINE VV AS 1
           AB-== BY ==CD-==.
           DISPLAY AB-VAL.
           STOP RUN.
