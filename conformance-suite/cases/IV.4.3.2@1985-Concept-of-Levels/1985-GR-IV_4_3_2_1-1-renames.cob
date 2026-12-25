      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_2_1-1-renames
      *> rules: [1985-GR-IV.4.3.2.1-1, 1985-FMT-VI.5.3.2,
      *>    GR-8.5.1.3.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.2.1: level-number 66 is for "Entries that specify
      *> elementary items or groups introduced by a RENAMES clause." CC
      *> renames one elementary numeric item, so it is an elementary
      *> numeric item; GG renames two items, so it is a group.
      *> Derivation: 123 + 1 = 124; GG holds ABC and 123, shown as
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  FA PIC X(3) VALUE "ABC".
           05  FC PIC 9(3) VALUE 123.
       66  CC RENAMES FC.
       66  GG RENAMES FA THRU FC.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 CC GIVING E.
           DISPLAY "[" E "]".
           DISPLAY "[" GG "]".
           STOP RUN.
