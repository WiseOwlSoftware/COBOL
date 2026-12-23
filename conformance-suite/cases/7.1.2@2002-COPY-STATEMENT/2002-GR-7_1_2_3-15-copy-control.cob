      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-15-copy-control
      *> rules: [2002-GR-7.1.2.3-15,
      *>    2014-GR-7.2.2.3-14]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> files: [W6KEEP.cpy]
      *>---
      *> §2002:7.1.2.3 GR15: the control of the refusal. A partial-word
      *> replacement that introduces none of the forbidden constructs is
      *> applied: CPX-VAL becomes CP-VAL, whose value is Z, after the A of
      *> the library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6CPYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CP-VAL PIC X VALUE "Z".
       01 W6-OUT PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY W6KEEP REPLACING LEADING ==CPX-== BY ==CP-==.
           STOP RUN.
