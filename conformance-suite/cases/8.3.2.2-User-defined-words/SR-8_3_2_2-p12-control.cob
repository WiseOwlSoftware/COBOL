      *>--- conformance-case
      *> id: SR-8_3_2_2-p12-control
      *> rules: [SR-8.3.2.2-p12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p12. Control of SR-8_3_2_2-p12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-ITEM PIC X(10) EXTERNAL AS "EXTDATA".
       PROCEDURE DIVISION.
           MOVE "EXT REF OK" TO EXT-ITEM
           DISPLAY EXT-ITEM
           STOP RUN.
       END PROGRAM EXTREFC.
