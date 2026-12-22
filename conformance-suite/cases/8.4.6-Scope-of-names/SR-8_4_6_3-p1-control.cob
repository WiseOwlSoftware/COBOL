      *>--- conformance-case
      *> id: SR-8_4_6_3-p1-control
      *> rules: [SR-8.4.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3. Control of SR-8_4_6_3-p1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8).
       PROCEDURE DIVISION.
       M.
           CALL "INNERP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       M.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM P3O.
