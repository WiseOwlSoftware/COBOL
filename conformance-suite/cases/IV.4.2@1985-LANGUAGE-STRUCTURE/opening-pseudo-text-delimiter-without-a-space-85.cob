      *>--- conformance-case
      *> id: opening-pseudo-text-delimiter-without-a-space-85
      *> rules: [1985-SR-IV.4.2.1-8, 1985-SR-IV.4.2.1-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: opening-pseudo-text-delimiter-without-a-space-85-control
      *>---
      *> §1985:IV.4.2.1 SR8: the separator space may precede a
      *> separator "except: ... The opening pseudo-text delimiter,
      *> where the preceding space is required". The word REPLACE
      *> adjoins the delimiter on the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSOPEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         REPLACE==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
