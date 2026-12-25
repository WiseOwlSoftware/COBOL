      *>--- conformance-case
      *> id: reference_modification_of_edited_items_control
      *> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1,
      *>    2002-SR-8.4.2.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of the three tests
      *> reference-modification-*-edited-under-strong.
      *> §2023:8.4.3.3.3 SR1 (§2014:8.4.2.3.2 SR1, §2002:8.4.2.3.2
      *> SR1): the edited items modified are those of W, which has no
      *> strong type. AB/CD (3:2) is /C, and the third position of 5
      *> in ZZ9 is 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDSTRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TS TYPEDEF STRONG.
           05  AE PIC XX/XX.
           05  NE PIC NN/NN USAGE NATIONAL.
           05  ZE PIC ZZ9.
       01  S TYPE TS.
       01  W.
           05  AE PIC XX/XX.
           05  NE PIC NN/NN USAGE NATIONAL.
           05  ZE PIC ZZ9.
       01  RA PIC X(2).
       01  RN PIC N(2) USAGE NATIONAL.
       01  RZ PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO AE OF S AE OF W.
           MOVE N"ABCD" TO NE OF S NE OF W.
           MOVE 5 TO ZE OF S ZE OF W.
           MOVE AE OF W (3:2) TO RA.
           MOVE NE OF W (3:2) TO RN.
           MOVE ZE OF W (3:1) TO RZ.
           DISPLAY RA.
           IF RN = N"/C" DISPLAY "NATIONAL /C"
           ELSE DISPLAY "NATIONAL WRONG".
           DISPLAY RZ.
           STOP RUN.
