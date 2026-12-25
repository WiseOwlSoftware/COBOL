      *>--- conformance-case
      *> id: external_record_name_of_an_internal_item_of_another_program
      *> rules: [SR-8.4.2.1-p3, 2014-SR-8.4.1-p3, 2002-SR-8.4.1.1-p3,
      *>    GR-8.3.2.2-L2.2, 2014-GR-8.3.1.1.1-L2.2,
      *>    2002-GR-8.3.1.1.1-L2.2, 2014-GR-13.18.22.3-1,
      *>    2002-GR-13.16.20.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.1 p3 (§2014:8.4.1 p3, §2002:8.4.1.1 p3): "The same
      *> name shall not be used both as the name of an external record and
      *> as the name of any other external data item described in the run
      *> unit." The record W of the called program is internal, so it may
      *> have the name of the external record, and is an item of its own:
      *> the called program displays SUBP, and the external record still
      *> holds MAIN after it.
      *> Fails if the name of an external record is refused for an internal
      *> item, or if the two items share their storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTNAMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "MAIN" TO W.
           CALL "EXTNAMB".
           DISPLAY W.
           STOP RUN.
       END PROGRAM EXTNAMA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTNAMB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "SUBP".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM EXTNAMB.
