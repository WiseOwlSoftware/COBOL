*>--- conformance-case
*> id: pb7703_strong_type_items_admitted
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1, 2002-SR-8.4.2.3.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB7703. SR1 of reference modification (§2002:8.4.2.3.2, §2014:8.4.2.3.2, §2023:8.4.3.3.3) admits "an alphanumeric-edited
      *> data item that is not subordinate to a strongly-typed group item" and "a national-edited data item that is not subordinate to a
      *> strongly-typed group item".
      *> The alphanumeric, alphabetic, national and boolean items of its list carry no such condition, so they are reference-modified
      *> under a strong type (V), and an edited item is under a weak one (W). MOVE "abcd" to XX/XX stores "ab/cd".
      *> A national or boolean result is compared with the literal of its positions.
      *> Fails if every item but PIC X is refused under the strong type, or if the weak type is taken for a strong one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7703C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 X PIC X(4).
          05 A PIC A(4).
          05 N PIC N(4) USAGE NATIONAL.
          05 B PIC 1(4) USAGE DISPLAY.
       01 TW TYPEDEF.
          05 E PIC XX/XX.
          05 F PIC NN/NN USAGE NATIONAL.
       01 V TYPE TS.
       01 W TYPE TW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "wxyz" TO X OF V
           MOVE "pqrs" TO A OF V
           MOVE N"klmn" TO N OF V
           MOVE B"1011" TO B OF V
           MOVE "abcd" TO E OF W
           MOVE N"efgh" TO F OF W
           DISPLAY X OF V (2:2) " " A OF V (2:2)
           IF N OF V (2:2) = N"lm" DISPLAY "NATIONAL" ELSE DISPLAY "NATIONAL WRONG" END-IF
           IF B OF V (2:2) = B"01" DISPLAY "BOOLEAN" ELSE DISPLAY "BOOLEAN WRONG" END-IF
           DISPLAY E OF W (2:2)
           IF F OF W (2:3) = N"f/g" DISPLAY "NATIONAL-EDITED" ELSE DISPLAY "NATIONAL-EDITED WRONG" END-IF
           STOP RUN.
