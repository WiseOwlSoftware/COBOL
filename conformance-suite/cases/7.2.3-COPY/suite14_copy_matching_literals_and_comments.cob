      *>--- conformance-case
      *> id: suite14_copy_matching_literals_and_comments
      *> rules: [GR-7.2.3.4-9, 2014-GR-7.2.2.3-10, 2002-GR-7.1.2.3-10,
      *>    GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1, 2002-GR-7.1.1.4-p1,
      *>    2002-GR-6.4-p1, 2002-GR-7.1.1.4-3]
      *> accept: {from: 2002}
      *> files: [W14MCH.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.3 GR10c.3: "each lowercase letter is equivalent to
      *> its corresponding uppercase letter"
      *> §2014:7.2.2.3 GR10c.6: "Comments, if any, are treated as a
      *> single space."
      *> In the library text the hexadecimal digits have the other case,
      *> the boolean literal the other quotation symbol, and a comment
      *> line and an inline comment stand between words that the
      *> REPLACING phrase names together. Each matches. CC matches the
      *> fourth operand, which is taken before the longer fifth.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1R8ZZKV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X(5).
       01 DD PIC X(4) VALUE "last".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14MCH REPLACING ==X"4a4B"== BY =="hex "==
               ==B'1'== BY =="bool "==
               ==AA BB== BY =="words "==
               ==CC== BY =="first "==
               ==CC DD== BY =="second"==.
               STOP RUN.
