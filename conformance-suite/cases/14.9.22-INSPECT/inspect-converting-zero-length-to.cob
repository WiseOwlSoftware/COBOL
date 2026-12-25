      *>--- conformance-case
      *> id: inspect-converting-zero-length-to
      *> rules: [2014-SR-14.9.21.2-3, SR-14.9.22.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: inspect-converting-zero-length-to-control
      *>---
      *> The leg of §2014:14.9.21.2 SR3, §2023:14.9.22.3 SR3: literal-5
      *> is a zero-length literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INZLCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT X CONVERTING "A" TO "".
           DISPLAY X.
           STOP RUN.
