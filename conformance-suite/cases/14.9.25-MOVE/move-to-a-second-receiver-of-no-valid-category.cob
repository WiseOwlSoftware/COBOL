      *>--- conformance-case
      *> id: move-to-a-second-receiver-of-no-valid-category
      *> rules: [2002-SR-14.8.24.2-8, 2014-SR-14.9.24.2-10,
      *>    SR-14.9.25.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move_to_two_receivers_of_valid_categories
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR10: table 16 "specifies the validity of the
      *> move." §2014:14.9.24.2 SR10 and §2002:14.8.24.2 SR8 print the
      *> same cells in table 17.
      *> Row Alphabetic: "Yes" for the first receiver, which is
      *> alphanumeric, and "No" for the second, which is numeric. Fails
      *> if only the first receiving item of a MOVE is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MV2RCVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SND  PIC A(3) VALUE "ABC".
       01 X-RCV  PIC X(5) VALUE "?????".
       01 X-RCV2 PIC X(4) VALUE "????".
       01 I-RCV  PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE A-SND TO X-RCV I-RCV
           DISPLAY "[" X-RCV "]"
           DISPLAY "[" X-RCV2 "]"
           STOP RUN.
