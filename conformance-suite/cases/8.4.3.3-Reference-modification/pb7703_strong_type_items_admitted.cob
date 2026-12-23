*>--- conformance-case
*> id: pb7703_strong_type_items_admitted
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7703. SR1 of reference modification (§2002:8.4.2.3.2, §2014:8.4.2.3.2, §2023:8.4.3.3.3) admits "an alphanumeric-edited
      *> data item that is not subordinate to a strongly-typed group item" and "a national-edited data item that is not subordinate to a
      *> strongly-typed group item".
      *> The alphanumeric, alphabetic, national and boolean items of its list carry no such condition, so they are reference-modified
      *> under a strong type (V), and an edited item is under a weak one (W). MOVE "abcd" to XX/XX stores "ab/cd".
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
           MOVE "wxyz" TO X
           MOVE "pqrs" TO A
           MOVE N"klmn" TO N
           MOVE B"1011" TO B
           MOVE "abcd" TO E
           MOVE N"efgh" TO F
           DISPLAY X(2:2) A(2:2) N(2:2) B(2:2)
           DISPLAY E(2:2) F(2:3)
           STOP RUN.
