      *>--- conformance-case
      *> id: pb6374-compute-bool-all-refmod-at-85
      *> rules: [GR-14.9.8.4-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB6374 - the refusal below the introducing edition of
      *> pb6374_compute_bool_all_refmod: COBOL-85 has no boolean data item
      *> and no boolean-compute statement (both COBOL-2002's), so the
      *> program is refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6374R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT VALUE B"00000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE B(1:8) = B-NOT ZERO
           STOP RUN.
