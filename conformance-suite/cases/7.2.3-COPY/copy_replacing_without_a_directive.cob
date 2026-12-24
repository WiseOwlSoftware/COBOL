      *>--- conformance-case
      *> id: copy_replacing_without_a_directive
      *> rules: [SR-7.2.3.3-10, SR-7.3.3-8, 2014-SR-7.2.2.2-12,
      *>    2014-SR-7.3.2-8, SR-7.2.3.3-5, 2014-SR-7.2.2.2-5,
      *>    SR-7.2.3.3-4, 2014-SR-7.2.2.2-4, 2002-SR-7.1.2.2-4,
      *>    SR-7.2.3.3-6, 2014-SR-7.2.2.2-6, 2014-SR-7.2.3.2-10,
      *>    2002-SR-7.1.2.2-5, 2002-SR-7.1.2.2-6]
      *> accept: {from: 2002}
      *> files: [CPWHOLE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR5, SR6 and SR10: a text-name, pseudo-text with
      *> a text-word, and no directive in the statement.
      *> The control of 5 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPWH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPWHOLE REPLACING ==PIC== BY ==PICTURE==.
       PROCEDURE DIVISION.
           DISPLAY AA-X
           STOP RUN.
