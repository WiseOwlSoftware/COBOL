      *>--- conformance-case
      *> id: GR-13_18_57_4-3
      *> rules: [GR-13.18.57.4-3, 2014-GR-13.18.57.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR3: "If a VALUE clause is specified in the
      *> data description of the subject of the entry, the content of
      *> the literal associated with that VALUE clause is used for the
      *> initial value associated with the subject of the entry."
      *> Each type has a VALUE clause of its own: T-NAME and T-NUM are
      *> elementary, T-GRP is a group. W-NAME, W-NUM and W-GRP have
      *> another VALUE clause, which gives WORLD, 007 and RR34. W-TWIN
      *> has none and takes the one of T-GRP, QQ12. Fails if the VALUE
      *> clause of the type, or none, is used for a subject that has
      *> its own, elementary or group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-NAME TYPEDEF PIC X(5) VALUE "HELLO".
       01 T-NUM TYPEDEF PIC 9(3) VALUE 42.
       01 T-GRP TYPEDEF VALUE "QQ12".
          05 H1 PIC X(2).
          05 H2 PIC 9(2).
       01 W-NAME TYPE T-NAME VALUE "WORLD".
       01 W-NUM TYPE T-NUM VALUE 7.
       01 W-GRP TYPE T-GRP VALUE "RR34".
       01 W-TWIN TYPE T-GRP.
       01  W-NAME-E PIC X(5).
       01  W-NUM-E PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE W-NAME TO W-NAME-E
           DISPLAY W-NAME-E
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           DISPLAY W-GRP
           DISPLAY W-TWIN
           STOP RUN.
