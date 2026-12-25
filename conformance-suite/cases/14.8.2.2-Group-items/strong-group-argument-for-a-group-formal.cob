      *>--- conformance-case
      *> id: strong-group-argument-for-a-group-formal
      *> rules: [2002-SR-14.7.1.1-p2, 2014-SR-14.8.1.1-p2,
      *>    SR-14.8.2.2-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong-group-argument-one-side-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2 (§2014:14.8.1.1, §2002:14.7.1.1): "If either
      *> the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type."
      *> Only the argument of the marked CALL is strongly typed; the
      *> formal parameter is an alphanumeric group of the same length.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGA.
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
           CALL "S02SGAT" AS NESTED USING TYPED
<<         CALL "S02SGAP" AS NESTED USING TYPED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGAT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF TYPE CT-T.
       PROCEDURE DIVISION USING LF.
       MAIN-P.
           DISPLAY "TYPED " CA OF LF
           GOBACK.
       END PROGRAM S02SGAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGAP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LGA PIC X(4).
       PROCEDURE DIVISION USING LG.
       MAIN-P.
           DISPLAY "PLAIN " LGA
           GOBACK.
       END PROGRAM S02SGAP.
       END PROGRAM S02SGA.
