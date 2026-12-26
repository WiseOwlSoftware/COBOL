      *>--- conformance-case
      *> id: external-record-of-the-container-not-described
      *> rules: [GR-8.6.7-1, 2014-GR-8.6.6-1, 2002-GR-8.6.6-1,
      *>    GR-8.6.7-2, 2014-GR-8.6.6-2, 2002-GR-8.6.6-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The reference and
      *>    the lack of a description are in the source text"}
      *> control: external_record_described_in_the_contained_program
      *> source-format: fixed
      *>---
      *> §2023:8.6.7, §2014:8.6.6, §2002:8.6.6: "The data content of
      *> an external data record may be referenced from any runtime
      *> element provided that the runtime element has described that
      *> record."
      *> The contained program has no description of the record, and
      *> the description in the program that contains it has no GLOBAL
      *> clause. So the marked line refers to no item it may name.
      *> Fails if an external record is taken as a global one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNOTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXREC-M411 EXTERNAL.
           05  EXVAL PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "OLD" TO EXVAL
           CALL "EXNOTDS"
           DISPLAY EXVAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNOTDS.
       PROCEDURE DIVISION.
       SUB-P.
<<         MOVE "NEW" TO EXVAL
           GOBACK.
       END PROGRAM EXNOTDS.
       END PROGRAM EXNOTD.
