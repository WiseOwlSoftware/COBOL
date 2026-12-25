      *>--- conformance-case
      *> id: external_record_described_in_the_contained_program
      *> rules: [GR-8.6.7-1, 2014-GR-8.6.6-1, 2002-GR-8.6.6-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.7, §2014:8.6.6, §2002:8.6.6: "The data content of
      *> an external data record may be referenced from any runtime
      *> element provided that the runtime element has described that
      *> record."
      *> The contained program describes the record too, so it stores
      *> into the one item that both describe. The control of
      *> external-record-of-the-container-not-described.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXDESC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXREC-M411 EXTERNAL.
           05  EXVAL PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "OLD" TO EXVAL
           CALL "EXDESCS"
           DISPLAY EXVAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXDESCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXREC-M411 EXTERNAL.
           05  EXVAL PIC X(3).
       PROCEDURE DIVISION.
       SUB-P.
           MOVE "NEW" TO EXVAL
           GOBACK.
       END PROGRAM EXDESCS.
       END PROGRAM EXDESC.
