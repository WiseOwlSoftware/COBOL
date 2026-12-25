      *>--- conformance-case
      *> id: 2014-SR-8_4_1_2_2-6-2-control
      *> rules: [2014-SR-8.4.1.2.2-6, 2014-GR-9.4-p1, 2002-GR-9.4-p1,
      *>    2002-SR-8.4.1.2.2-6, GR-9.4-p1, SR-8.4.2.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-8_4_1_2_2-6-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD1F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION ADD1F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALL-USER-FUNCTION-ARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9(4) OCCURS 3 VALUE 5.
       01 R PIC 9(4).
       01 RE PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ADD1F (E (2))
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
       END PROGRAM ALL-USER-FUNCTION-ARG.
