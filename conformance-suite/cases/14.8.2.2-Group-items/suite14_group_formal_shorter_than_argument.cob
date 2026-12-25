      *>--- conformance-case
      *> id: suite14_group_formal_shorter_than_argument
      *> rules: [SR-14.8.2.2-1, 2014-SR-14.8.1.1-1,
      *>    2002-SR-14.7.1.1-1, SR-14.8.2.1-p2, 2014-SR-14.8.1-p2,
      *>    2002-SR-14.7.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR1: "the formal parameter shall be described
      *> with the same number or a smaller number of bytes as the
      *> corresponding argument"
      *> A group formal parameter of three bytes takes an elementary
      *> alphanumeric argument of five.
      *> §2014:14.8.1: the rules for group items also apply where the
      *> argument alone is a group: the elementary formal parameter
      *> PIC X(3) takes the group G of five bytes. The rules for
      *> elementary items, the same PICTURE among them, refuse it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5P4CYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       01 G.
          05 G1 PIC X(2) VALUE "PQ".
          05 G2 PIC X(3) VALUE "RST".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W5P4CYNN" AS NESTED USING W
           DISPLAY W
           CALL "W5P4CYNE" AS NESTED USING G
           DISPLAY G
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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5P4CYNE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L
           MOVE "xyz" TO L
           GOBACK.
       END PROGRAM W5P4CYNE.
       END PROGRAM W5P4CYN.
