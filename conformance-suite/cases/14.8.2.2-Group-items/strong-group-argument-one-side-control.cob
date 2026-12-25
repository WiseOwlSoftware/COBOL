      *>--- conformance-case
      *> id: strong-group-argument-one-side-control
      *> rules: [2002-SR-14.7.1.1-p2, 2014-SR-14.8.1.1-p2,
      *>    SR-14.8.2.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2 (§2014:14.8.1.1, §2002:14.7.1.1): "If either
      *> the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type."
      *> Each argument is like its formal parameter: an item of the
      *> type for the strongly typed one, an alphanumeric group for the
      *> other. The control of
      *> pb427-strong-group-argument-not-same-type and of
      *> strong-group-argument-for-a-group-formal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGC.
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
           CALL "S02SGCT" AS NESTED USING TYPED
           CALL "S02SGCP" AS NESTED USING PLAING
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGCT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF TYPE CT-T.
       PROCEDURE DIVISION USING LF.
       MAIN-P.
           DISPLAY "TYPED " CA OF LF
           GOBACK.
       END PROGRAM S02SGCT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SGCP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LGA PIC X(4).
       PROCEDURE DIVISION USING LG.
       MAIN-P.
           DISPLAY "PLAIN " LGA
           GOBACK.
       END PROGRAM S02SGCP.
       END PROGRAM S02SGC.
