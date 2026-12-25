      *>--- conformance-case
      *> id: move_to_two_receivers_of_valid_categories
      *> rules: [2002-SR-14.8.24.2-8, 2014-SR-14.9.24.2-10,
      *>    SR-14.9.25.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of move-to-a-second-receiver-of-no-valid-category:
      *> the second receiver is alphanumeric too, "Yes" in the row
      *> Alphabetic of the table. Both items hold ABC and spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MV2RCVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SND  PIC A(3) VALUE "ABC".
       01 X-RCV  PIC X(5) VALUE "?????".
       01 X-RCV2 PIC X(4) VALUE "????".
       01 I-RCV  PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A-SND TO X-RCV X-RCV2
           DISPLAY "[" X-RCV "]"
           DISPLAY "[" X-RCV2 "]"
           STOP RUN.
