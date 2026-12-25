      *>--- conformance-case
      *> id: pb919-index-name-ambiguous
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1, 2014-SR-8.4.1.1-1,
      *>    2002-SR-8.4.1.1.2-1, 2014-SR-8.4.1.1.2-1,
      *>    2002-SR-8.4.1.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb919-index-name-ambiguous-control
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:8.4.2.2.3 SR1: "For each non unique user-defined name that is explicitly referenced,
      *> uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity of
      *> reference." TA and TB each declare INDEXED BY IX; the bare SET IX names neither uniquely, so it is
      *> refused (COBOL1639) - SR6's IX OF EA / IX OF EB is the conforming spelling (the positive companion
      *> 85/pb919_index_name_qualified). Before kb/Work PB919 this compiled clean and both tables silently
      *> shared one index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W57PB919N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA VALUE "123".
          05 EA PIC X OCCURS 3 INDEXED BY IX.
       01 TB VALUE "4567".
          05 EB PIC X OCCURS 4 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX OF EB TO 1
<<         SET IX TO 2
           DISPLAY EA (IX OF EA) EB (IX OF EB)
           STOP RUN.
