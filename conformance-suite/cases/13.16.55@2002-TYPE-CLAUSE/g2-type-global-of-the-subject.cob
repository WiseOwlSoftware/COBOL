      *>--- conformance-case
      *> id: g2-type-global-of-the-subject
      *> rules: [2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1,
      *>    GR-13.18.57.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-type-global-not-carried: V has a GLOBAL
      *> clause of its own, so the contained program may name it. W and
      *> V both have the VALUE of the type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF GLOBAL PIC X(4) VALUE "TTTT".
       01  V GLOBAL TYPE T.
       PROCEDURE DIVISION.
           CALL "G2TYX03I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX03I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W TYPE T.
       PROCEDURE DIVISION.
           DISPLAY W.
           DISPLAY V.
           GOBACK.
       END PROGRAM G2TYX03I.
       END PROGRAM G2TYX03.
