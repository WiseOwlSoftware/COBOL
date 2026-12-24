      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-15-copy-introduced
      *> rules: [2002-GR-7.1.2.3-15,
      *>    2014-GR-7.2.2.3-14]
      *> source-format: fixed
      *> files: [W6INTRO.cpy, W6INNER.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR15: "The replacing action of a COPY statement shall
      *> not introduce a COPY statement, a SOURCE FORMAT directive, a
      *> comment, or a blank line." The library text W6INTRO holds the
      *> partial word CP-PY, which LEADING ==CP-== BY ==CO== turns into a
      *> COPY statement, so WiseOwl refuses it with COBOL2574. The control is
      *> 2002-GR-7_1_2_3-15-copy-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6CPYI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY W6INTRO REPLACING LEADING ==CP-== BY ==CO==.
           STOP RUN.
