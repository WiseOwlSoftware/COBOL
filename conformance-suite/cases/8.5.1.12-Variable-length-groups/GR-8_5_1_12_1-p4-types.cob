      *>--- conformance-case
      *> id: GR-8_5_1_12_1-p4-types
      *> rules: [GR-8.5.1.12.1-p4, 2014-GR-8.5.1.9-p4]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the types of the
      *>    two operands are in the text"}
      *> control: GR-8_5_1_12_1-p4-types-control
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1 p4, §2014:8.5.1.9 p4: "Two fixed-length groups
      *> are always compatible, unless they are strongly typed and have
      *> different type definitions." The marked MOVE is between V1 of
      *> the type S1 and V3 of the type S2, whose definitions differ.
      *> The rules of MOVE forbid it for the same reason.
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
<<         MOVE V1 TO V3
           DISPLAY A OF V2
           STOP RUN.
