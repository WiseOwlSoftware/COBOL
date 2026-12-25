      *>--- conformance-case
      *> id: float_decimal_words_in_and_outside_their_contexts
      *> rules: [2014-SR-8.10-T1.22, 2014-SR-8.10-T1.8,
      *>    2014-SR-8.10-T1.15, 2014-SR-8.10-T1.26, 2014-SR-8.10-T1.27,
      *>    SR-8.10-T2.2, SR-8.10-T1.12, SR-8.10-T1.22, SR-8.10-T2.7,
      *>    SR-8.10-T2.8]
      *> accept: {from: 2014}
      *> requires: [A.3-13, A.3-19, A.3-20, A.3-21]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2014:8.10): "If a context-sensitive word is used
      *> where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is
      *> treated as a user-defined word".
      *> FLOAT-DECIMAL is a keyword in the OPTIONS paragraph.
      *> BINARY-ENCODING, DECIMAL-ENCODING, HIGH-ORDER-LEFT and
      *> HIGH-ORDER-RIGHT are keywords in the FLOAT-DECIMAL clause and
      *> in the USAGE clause. In the same program they are the names of
      *> data items.
      *> A MOVE between the items converts the encoding and keeps the
      *> value 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FDW.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8FDWB"
           CALL "C8FDWD"
           STOP RUN.
       END PROGRAM C8FDW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FDWB.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING HIGH-ORDER-LEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLOAT-DECIMAL PIC X(4) VALUE "NAME".
       01  BINARY-ENCODING PIC X(4) VALUE "NAME".
       01  HIGH-ORDER-LEFT PIC X(4) VALUE "NAME".
       01  D-NONE USAGE FLOAT-DECIMAL-16.
       01  D-BIN USAGE FLOAT-DECIMAL-16
             BINARY-ENCODING HIGH-ORDER-LEFT.
       01  D-DEC USAGE FLOAT-DECIMAL-16
             DECIMAL-ENCODING HIGH-ORDER-LEFT.
       01  E PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FLOAT-DECIMAL " " BINARY-ENCODING
             " " HIGH-ORDER-LEFT
           MOVE 1.5 TO D-NONE
           MOVE D-NONE TO D-BIN
           MOVE D-BIN TO D-DEC
           MOVE D-DEC TO E
           DISPLAY E
           GOBACK.
       END PROGRAM C8FDWB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8FDWD.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS DECIMAL-ENCODING HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLOAT-DECIMAL PIC X(4) VALUE "NAME".
       01  DECIMAL-ENCODING PIC X(4) VALUE "NAME".
       01  HIGH-ORDER-RIGHT PIC X(4) VALUE "NAME".
       01  D-NONE USAGE FLOAT-DECIMAL-16.
       01  D-BIN USAGE FLOAT-DECIMAL-16
             BINARY-ENCODING HIGH-ORDER-RIGHT.
       01  D-DEC USAGE FLOAT-DECIMAL-16
             DECIMAL-ENCODING HIGH-ORDER-RIGHT.
       01  E PIC 9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY FLOAT-DECIMAL " " DECIMAL-ENCODING
             " " HIGH-ORDER-RIGHT
           MOVE 1.5 TO D-NONE
           MOVE D-NONE TO D-BIN
           MOVE D-BIN TO D-DEC
           MOVE D-DEC TO E
           DISPLAY E
           GOBACK.
       END PROGRAM C8FDWD.
