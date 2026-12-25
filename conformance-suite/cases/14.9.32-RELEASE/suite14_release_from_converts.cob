      *>--- conformance-case
      *> id: suite14_release_from_converts
      *> rules: [1985-GR-XI.4.2.4-3, 2002-GR-14.8.30.3-4,
      *>    2014-GR-14.9.30.3-4, GR-14.9.32.4-4, FMT-14.9.32.2,
      *>    2014-FMT-14.9.30.1, 2002-FMT-14.8.30.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.30.3 GR4: "The result of the execution of a RELEASE
      *> statement with the FROM phrase is equivalent to the execution
      *> of the following statements in the order specified:" first
      *> MOVE identifier-1 TO record-name-1.
      *> The record is PIC 9(4). The alphanumeric 12 is taken as the
      *> integer 12 and the signed -3.4 as 3, without sign or fraction.
      *> A copy of the characters of either item would leave 12 at the
      *> left of the record, or the digits 34. The other editions state
      *> the same (§1985:XI.4.2.4 GR3, §2002:14.8.30.3 GR4,
      *> §2023:14.9.32.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W293298A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "w14rel.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9(4).
       WORKING-STORAGE SECTION.
       01  A1 PIC X(2) VALUE "12".
       01  N1 PIC S9V9 VALUE -3.4.
       01  R-E PIC ZZZ9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           STOP RUN.
       IN-S SECTION.
       IN-P.
           RELEASE SR FROM A1
           RELEASE SR FROM N1.
       OUT-S SECTION.
       OUT-P.
           PERFORM UNTIL AT-END = "Y"
               RETURN SW
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE SR TO R-E
                       DISPLAY R-E
               END-RETURN
           END-PERFORM.
