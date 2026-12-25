      *>--- conformance-case
      *> id: 2014-GR-13_18_63_3-22
      *> rules: [2014-GR-13.18.63.3-22, 2002-GR-13.16.61.3-21,
      *>    GR-13.18.63.4-26]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.3 GR22 (§2002:13.16.61.3 GR21, §2023:13.18.63.4
      *> GR26): "If the associated conditional variable is an elementary
      *> item, the content validation entries take effect only if the
      *> conditional variable's associated internal indicator indicates
      *> that the item is valid on format." Here the conditional
      *> variable G is a group, so its entry takes effect although the
      *> item N in it is invalid on format: ZAB sets both status items.
      *> 2AB is valid on format and not the value allowed; 1AB is. A
      *> compiler that skips the entry of a group with an item invalid
      *> on format shows [E ] in the last line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G.
             88 GV VALUE "1AB" VALID.
             10 N PIC 9.
             10 X PIC XX.
       01  ST.
           05  SF PIC X VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR N.
           05  SC PIC X VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT
               FOR G.
       PROCEDURE DIVISION.
           MOVE "1AB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "1[" ST "]"
           MOVE "2AB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "2[" ST "]"
           MOVE "ZAB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "Z[" ST "]"
           STOP RUN.
       END PROGRAM G22.
