      *>--- conformance-case
      *> id: suite14_group_formal_shorter_than_argument
      *> rules: [SR-14.8.2.2-1, 2014-SR-14.8.1.1-1, 2002-SR-14.7.1.1-1,
      *>    SR-14.8.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR1: "the formal parameter shall be described
      *> with the same number or a smaller number of bytes as the
      *> corresponding argument"
      *> A group formal parameter of three bytes takes an elementary
      *> alphanumeric argument of five.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5P4CYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W5P4CYNN" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5P4CYNN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X.
          05 L2 PIC XX.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L2
           MOVE "YZ" TO L2
           GOBACK.
       END PROGRAM W5P4CYNN.
       END PROGRAM W5P4CYN.
