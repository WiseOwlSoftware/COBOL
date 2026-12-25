      *>--- conformance-case
      *> id: reference-modification-alphanumeric-edited-under-strong
      *> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1,
      *>    2002-SR-8.4.2.3.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: reference_modification_of_edited_items_control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.3.3 SR1 (§2014:8.4.2.3.2 SR1, §2002:8.4.2.3.2
      *> SR1): identifier-1 may be an alphanumeric-edited data item
      *> "that is not subordinate to a strongly-typed group item".
      *> That of the marked line is subordinate to S, whose type is
      *> strong.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDSTR.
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
<<         MOVE AE OF S (3:2) TO RA.
           MOVE NE OF W (3:2) TO RN.
           MOVE ZE OF W (3:1) TO RZ.
           DISPLAY RA.
           IF RN = N"/C" DISPLAY "NATIONAL /C"
           ELSE DISPLAY "NATIONAL WRONG".
           DISPLAY RZ.
           STOP RUN.
