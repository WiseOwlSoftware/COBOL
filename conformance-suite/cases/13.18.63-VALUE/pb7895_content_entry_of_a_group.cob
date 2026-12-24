      *>--- conformance-case
      *> id: pb7895_content_entry_of_a_group
      *> rules: [SR-13.18.63.3-1, 2002-SR-13.16.61.2-1,
      *>    2014-SR-13.18.63.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7895. The control of the pb7895 refusals: a level 88
      *> entry of the content-validation format may follow a group that
      *> is neither strongly typed nor variable-length, here in a weak
      *> type and in a group with a fixed table; and in a strong type
      *> it may follow an elementary item, which is no group item.
      *> DERIVATION: S and G hold the value their entry names invalid,
      *> so VALIDATE stores the VALIDATE-STATUS literal "E" of each
      *> (§2023:14.9.50.4 GR6); U holds another value, so its status
      *> item is set to space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TW TYPEDEF.
          05 G1.
             88 VALUE "XX" IS INVALID.
             10 F1 PIC X(2).
       01 TS TYPEDEF STRONG.
          05 F2 PIC X(2).
             88 VALUE "XX" IS INVALID.
       01 S TYPE TW.
       01 G.
          88 VALUE "ABCDE" IS INVALID.
          05 F3 PIC X(2).
          05 D PIC X OCCURS 3.
       01 U TYPE TS.
       01 E1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR G1 OF S.
       01 E2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR G.
       01 E3 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR F2 OF U.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XX" TO F1 OF S
           MOVE "ABCDE" TO G
           MOVE "OK" TO F2 OF U
           VALIDATE S G U
           DISPLAY "[" E1 E2 E3 "]"
           STOP RUN.
