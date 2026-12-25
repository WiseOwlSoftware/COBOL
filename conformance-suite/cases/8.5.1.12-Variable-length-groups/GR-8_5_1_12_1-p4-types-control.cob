      *>--- conformance-case
      *> id: GR-8_5_1_12_1-p4-types-control
      *> rules: [GR-8.5.1.12.1-p4, 2014-GR-8.5.1.9-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1 p4, §2014:8.5.1.9 p4: "Two fixed-length groups
      *> are always compatible, unless they are strongly typed and have
      *> different type definitions." V1 and V2 are strongly typed and
      *> have the type S1. The control of GR-8_5_1_12_1-p4-types.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWOTYPES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 TYPEDEF STRONG.
           05  A PIC X(2).
       01  S2 TYPEDEF STRONG.
           05  B PIC 9(2).
       01  V1 TYPE S1.
       01  V2 TYPE S1.
       01  V3 TYPE S2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO A OF V1
           MOVE V1 TO V2
           DISPLAY A OF V2
           STOP RUN.
