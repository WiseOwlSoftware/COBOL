      *>--- conformance-case
      *> id: suite14-group-formal-longer-than-argument
      *> rules: [SR-14.8.2.2-1, 2014-SR-14.8.1.1-1, 2002-SR-14.7.1.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_group_formal_shorter_than_argument
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR1: "the formal parameter shall be described
      *> with the same number or a smaller number of bytes as the
      *> corresponding argument"
      *> The group formal parameter has three bytes and the argument
      *> two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1H1MOD5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "W1H1MOD5N" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1H1MOD5N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X.
          05 L2 PIC XX.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L2
           GOBACK.
       END PROGRAM W1H1MOD5N.
       END PROGRAM W1H1MOD5.
