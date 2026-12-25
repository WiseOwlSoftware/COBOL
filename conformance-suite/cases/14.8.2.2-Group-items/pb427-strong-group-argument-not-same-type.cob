      *>--- conformance-case
      *> id: pb427-strong-group-argument-not-same-type
      *> rules: [SR-14.8.2.2-2, 2014-GR-8.5.3-p6, SR-14.8.2.2-p2,
      *>    2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument and the formal parameter are both
      *>    described in the compilation group."}
      *> control: strong-group-argument-one-side-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2 (§2014:14.8.1.1, §2002:14.7.1.1): "If either
      *> the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type."
      *> Only the formal parameter of the marked CALL is strongly
      *> typed; the argument is an alphanumeric group of the same
      *> length. Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427ARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CT-T IS TYPEDEF STRONG GLOBAL.
          05 CA PIC X(4).
       01 PLAING.
          05 PA PIC X(4) VALUE "WXYZ".
       01 TYPED TYPE CT-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO CA OF TYPED
<<         CALL "PB427ARGT" AS NESTED USING PLAING
           CALL "PB427ARGP" AS NESTED USING PLAING
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427ARGT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF TYPE CT-T.
       PROCEDURE DIVISION USING LF.
       MAIN-P.
           DISPLAY "TYPED " CA OF LF
           GOBACK.
       END PROGRAM PB427ARGT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427ARGP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LGA PIC X(4).
       PROCEDURE DIVISION USING LG.
       MAIN-P.
           DISPLAY "PLAIN " LGA
           GOBACK.
       END PROGRAM PB427ARGP.
       END PROGRAM PB427ARG.
