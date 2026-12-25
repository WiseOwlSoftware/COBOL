      *>--- conformance-case
      *> id: e85-copy-and-replace-outside-the-divisions
      *> rules: [1985-SR-IV.5.2-p1, 1985-SR-VI.2.2-p1, 1985-SR-X.2.2-p1]
      *> accept: [85]
      *> files: [A16CPID.cpy, A16CPEV.cpy]
      *> source-format: fixed
      *>---
      *> §1985:IV.5.2: "With the exception of COPY and REPLACE
      *> statements and the end program header, the statements,
      *> entries, paragraphs, and sections of a COBOL source program
      *> are grouped into four divisions" (§1985:VI.2.2 and §1985:X.2.2
      *> the same). The source begins with a COPY statement, whose text
      *> holds the Identification Division; a second one brings the
      *> Environment Division, and a REPLACE statement stands before
      *> the Procedure Division. Fails if a source program has to begin
      *> with a division header.
       COPY A16CPID.
       COPY A16CPEV.
       REPLACE ==WHAT== BY =="COPIED"==.
       PROCEDURE DIVISION.
       P1.
           DISPLAY WHAT.
           STOP RUN.
