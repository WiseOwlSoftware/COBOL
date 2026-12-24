      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-15-comment-introduced
      *> rules: [2002-GR-7.1.2.3-15,
      *>    2014-GR-7.2.2.3-14]
      *> source-format: fixed
      *> files: [W6CMNT.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR15: "The replacing action of a COPY statement shall
      *> not introduce a COPY statement, a SOURCE FORMAT directive, a
      *> comment, or a blank line." The library text W6CMNT holds the text
      *> word CP->NOTE, whose leading CP- the partial word replacement
      *> turns into an asterisk: the result *>NOTE is a comment, so
      *> WiseOwl refuses it with COBOL2574. The control is
      *> 2002-GR-7_1_2_3-15-copy-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6CMTI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY W6CMNT REPLACING LEADING ==CP-== BY ==*==.
           STOP RUN.
