      *>--- conformance-case
      *> id: suite14_release_from_literal_converts
      *> rules: [2002-GR-14.8.30.3-4, 2014-GR-14.9.30.3-4,
      *>    GR-14.9.32.4-4, FMT-14.9.32.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.30.3 GR4 (§2002:14.8.30.3 GR4, §2023:14.9.32.4
      *> GR4): RELEASE with the FROM phrase is equivalent to "MOVE
      *> literal-1 TO record-name-1" and the RELEASE without the
      *> phrase.
      *> The record is PIC 9(4). The literal 7 is right-aligned, 1.9
      *> loses its fraction, "15" is taken as the integer 15, and the
      *> content of the numeric-edited E1, 21.9, is de-edited and then
      *> truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W075DD02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "w14rel.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9(4).
       WORKING-STORAGE SECTION.
       01  E1 PIC ZZ9.9.
       01  R-E PIC ZZZ9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 21.9 TO E1
           SORT SW ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           STOP RUN.
       IN-S SECTION.
       IN-P.
           RELEASE SR FROM 7
           RELEASE SR FROM 1.9
           RELEASE SR FROM "15"
           RELEASE SR FROM E1.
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
