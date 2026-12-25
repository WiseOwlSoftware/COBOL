      *>--- conformance-case
      *> id: FMT-13_5_2
      *> rules: [FMT-13.5.2, 2014-FMT-13.5.1, FMT-13.2.1,
      *>    2014-FMT-13.2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.5.2 (§2014:13.5.1): a 77-level entry, a constant
      *> entry, a type declaration, a record and a second 77-level
      *> entry, so each of the four kinds stands in the section, a kind
      *> twice and none in a fixed order. F2 has the type: ABC and XYZ.
      *> 12 + 3 = 15.
      *> Fails if a kind or the order is refused, if the type is not
      *> applied to F2, or if LIM is not 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT PIC 9(2) VALUE 7.
       01  LIM CONSTANT AS 12.
       01  CODE-T TYPEDEF PIC X(3).
       01  REC.
           05 F1 PIC X(3) VALUE "ABC".
           05 F2 TYPE CODE-T.
       77  N2 PIC 9(2) VALUE 3.
       01  CNT-E PIC Z9.
       01  N2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO F2
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           DISPLAY REC
           COMPUTE N2 = LIM + N2
           MOVE N2 TO N2-E
           DISPLAY N2-E
           STOP RUN.
