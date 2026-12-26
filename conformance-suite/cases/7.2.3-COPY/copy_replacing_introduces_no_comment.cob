      *>--- conformance-case
      *> id: copy_replacing_introduces_no_comment
      *> rules: [GR-7.2.3.4-13, 2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-15,
      *>    2002-SR-7.1.1.3-p1, 2014-SR-7.2.1.3-p1, SR-7.2.2.4-p1]
      *> accept: {from: 2002}
      *> files: [CPYSPOT.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR13 (§2014:7.2.2.3 GR14, §2002:7.1.2.3 GR15):
      *> "The replacing action of a COPY statement shall not introduce a
      *> COPY statement, a SOURCE FORMAT directive, a comment, or a
      *> blank line." Pseudo-text may have comments (§2023:7.2.2.4,
      *> §2014:7.2.1.3, §2002:7.1.1.3). Here pseudo-text-2 has one
      *> between the words of a DISPLAY statement, an inline comment in
      *> the first COPY statement and a comment line in the second. No
      *> comment is introduced, so the literal after it is an operand of
      *> the statement.
      *> A compiler that puts the comment into the logical line of the
      *> resultant text loses the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINTRO.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYSPOT REPLACING ==QQSPOT== BY ==DISPLAY *> a note
               "X".==.
           COPY CPYSPOT REPLACING ==QQSPOT== BY ==DISPLAY
      * a comment line
               "Y".==.
           STOP RUN.
