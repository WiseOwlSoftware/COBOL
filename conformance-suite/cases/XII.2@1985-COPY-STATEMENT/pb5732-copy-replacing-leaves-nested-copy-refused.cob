      *>--- conformance-case
      *> id: pb5732-copy-replacing-leaves-nested-copy-refused
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [PB5732A.cpy, PB5732Z.cpy]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the text of the COPY
      *>    statement and the library text decide it"}
      *> control: pb5732-copy-replacing-produces-comment-entry
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement."
      *> The REPLACING phrase matches nothing in PB5732A, so the text
      *> produced is PLACEHOLDER. COPY PB5732Z. and holds a COPY
      *> statement. In the control the phrase makes it the AUTHOR
      *> paragraph, whose comment-entry holds the word COPY
      *> (§1985:XII.2.3 SR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5732S.
<<     COPY PB5732A REPLACING ==OTHER== BY
       ==AUTHOR==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X=" X.
           STOP RUN.
