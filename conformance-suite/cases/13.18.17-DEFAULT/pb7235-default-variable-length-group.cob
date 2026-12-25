      *>--- conformance-case
      *> id: pb7235-default-variable-length-group
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.17.4-3, GR-13.18.17.4-4, GR-13.18.18.4-3,
      *>    SR-8.10-T2.29, GR-14.9.50.4-6]
      *> accept: {from: 2023}
      *> requires: [A.4.5, A.4.14]
      *> source-format: fixed
      *>---
      *> The default value of a variable-length group (§2023:8.5.1.12),
      *> moved by its DESTINATION clause. A default value is established
      *> for an alphanumeric group whose subordinate elementary items
      *> "are implicitly or explicitly of usage display and contain all
      *> spaces" (§2023:13.18.17.4 GR1b); a dynamic-length item of
      *> length zero contains no character that is not a space.
      *>   G (no DEFAULT clause): "the default value is that which would
      *>   be supplied for the data item by the execution of an implicit
      *>   INITIALIZE statement" (GR3), which sets a dynamic-length
      *>   item's length to zero (§2023:14.9.20.4 GR7) and GN to spaces.
      *>   H (DEFAULT DH): the default is DH's value (GR2).
      *>   J (DEFAULT NONE): with all spaces "any DESTINATION clause
      *>   specified for the data item is ignored" (GR4).
      *> Each destination moves the default, or the content when none is
      *> established (§2023:13.18.18.4 GR2, GR3).
      *> K's condition reads H, and a reference "uses the default value
      *> rather than the actual content of the item" once one is
      *> established (GR1).
      *>   Run 1, GT "ADAMS", HT "BAKER", JT "COLE" (not spaces): the
      *>   content moves: [ADAMS|12] [BAKER|34] [COLE|56]; H is not DH,
      *>   so K is valid: V.
      *>   Run 2, every item spaces: G's default [|  ], H's DH
      *>   [DEFAULT|77], J's destination unchanged [OLD|99]; H reads DH,
      *>   so K is invalid: R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235VG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DH.
          05 DHT PIC X DYNAMIC LENGTH LIMIT 20.
          05 DHN PIC XX.
       01 R.
          05 G DESTINATION OG.
             10 GT PIC X DYNAMIC LENGTH LIMIT 20.
             10 GN PIC XX.
          05 H DEFAULT DH DESTINATION OH.
             10 HT PIC X DYNAMIC LENGTH LIMIT 20.
             10 HN PIC XX.
          05 J DEFAULT NONE DESTINATION OJ.
             10 JT PIC X DYNAMIC LENGTH LIMIT 20.
             10 JN PIC XX.
          05 K PIC X INVALID WHEN H = DH.
       01 MK PIC X VALIDATE-STATUS "R" WHEN ERROR FOR K
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR K.
       01 OG.
          05 OGT PIC X DYNAMIC LENGTH LIMIT 20.
          05 OGN PIC XX.
       01 OH.
          05 OHT PIC X DYNAMIC LENGTH LIMIT 20.
          05 OHN PIC XX.
       01 OJ.
          05 OJT PIC X DYNAMIC LENGTH LIMIT 20.
          05 OJN PIC XX.
       PROCEDURE DIVISION.
           MOVE "?" TO OGT OHT
           MOVE "??" TO OGN OHN
           MOVE "DEFAULT" TO DHT
           MOVE "77" TO DHN
           MOVE "ADAMS" TO GT
           MOVE "12" TO GN
           MOVE "BAKER" TO HT
           MOVE "34" TO HN
           MOVE "COLE" TO JT
           MOVE "56" TO JN
           MOVE "*" TO MK
           VALIDATE R
           DISPLAY MK " [" OGT "|" OGN "] [" OHT "|" OHN "] ["
                   OJT "|" OJN "]"
           MOVE "   " TO GT HT JT
           MOVE SPACES TO GN HN JN
           MOVE "OLD" TO OJT
           MOVE "99" TO OJN
           MOVE "*" TO MK
           VALIDATE R
           DISPLAY MK " [" OGT "|" OGN "] [" OHT "|" OHN "] ["
                   OJT "|" OJN "]"
           STOP RUN.
