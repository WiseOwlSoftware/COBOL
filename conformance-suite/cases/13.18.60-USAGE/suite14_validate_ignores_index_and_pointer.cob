      *>--- conformance-case
      *> id: suite14_validate_ignores_index_and_pointer
      *> rules: [GR-13.18.60.4-3, 2014-GR-13.18.60.3-3,
      *>    2014-GR-14.9.46.3-2, 2002-GR-13.16.58.3-3, GR-14.9.50.4-2,
      *>    2002-GR-14.8.46.3-2, 2002-SR-13.16.58.2-13]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.3 GR3: "A data item with usage index, object
      *> reference, pointer, function-pointer, or program-pointer is
      *> ignored by the VALIDATE statement" (§2023:13.18.60.4 GR3 adds
      *> message-tag). The index item has no defined content and the
      *> pointers and the object reference OB are null; the numeric item
      *> alone decides. "Failure of
      *> this check results in the setting of the data item's internal
      *> indicator to invalid on format": a letter is no content of
      *> PIC 9.
      *> A VALIDATE-STATUS clause of an item that the statement does not
      *> reference leaves its subject unchanged (§2014:13.18.62.3 GR6).
      *>   1  V: X is valid -> "V", MN unchanged; no condition.
      *>   2  Q: N is valid -> MN is "V"; no condition.
      *>   3  Q: N holds a letter -> MN is "E", and EC-VALIDATE-FORMAT
      *>      runs the USE procedure (§2014:14.9.46.3 GR6 e).
       >>TURN EC-VALIDATE-FORMAT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 P USAGE POINTER.
          05 X PIC 9.
          05 PP USAGE PROGRAM-POINTER.
          05 OB USAGE OBJECT REFERENCE.
       01 V TYPE T.
       01 Q.
          05 IX USAGE INDEX.
          05 N PIC 9.
       01 QR REDEFINES Q.
          05 FILLER USAGE INDEX.
          05 NX PIC X.
       01 MX PIC X VALIDATE-STATUS "E" WHEN ERROR FOR X OF V
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR X OF V.
       01 MN PIC X VALIDATE-STATUS "E" WHEN ERROR FOR N
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-P.
           DISPLAY "INVALID ON FORMAT".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "*" TO MX MN
           MOVE 1 TO X OF V
           MOVE 5 TO N
           VALIDATE V
           DISPLAY "1 [" MX MN "]"
           VALIDATE Q
           DISPLAY "2 [" MX MN "]"
           MOVE "A" TO NX
           VALIDATE Q
           DISPLAY "3 [" MX MN "]"
           STOP RUN.
