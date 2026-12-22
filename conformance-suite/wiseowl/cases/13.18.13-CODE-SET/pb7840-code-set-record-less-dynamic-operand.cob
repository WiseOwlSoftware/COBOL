      *>--- conformance-case
      *> id: pb7840-code-set-record-less-dynamic-operand
      *> rules: [GR-13.18.13.4-4]
      *> requires: [A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.13.4 GR4 (2014 13.18.13.3 GR4, 2002 13.16.13.3 GR4): "If there are no record description
      *> entries associated with the file, the record description used for conversion is the description of the
      *> identifier or literal specified in the FROM phrase of a WRITE or REWRITE statement specifying the FILE phrase.",
      *> "Alphabet-name-1 is used for code-set conversion of each data item described with usage display in the selected
      *> record description entry.", "Alphabet-name-2 is used for code-set conversion of each data item described with
      *> usage national in the selected record description entry.", and its NOTE: "There is no conversion of data items
      *> described with other usages unless a FORMAT clause applies."
      *> WD mixes a binary item with a dynamic-length item, so its items have no fixed place in the record and this
      *> implementation has no plan of which characters to convert: it refuses the statement by name, COBOL7344
      *> (docs/conformance/5/A.4.8.md, "Not provided"), and never writes a converted binary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7840F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7840F.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-EBC
           RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  WD.
           05  WD-T PIC X DYNAMIC LENGTH LIMIT 20.
           05  WD-B PIC 9(8) COMP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WD-T.
           MOVE 5 TO WD-B.
           OPEN OUTPUT F.
           WRITE FILE F FROM WD.
           CLOSE F.
           STOP RUN.
