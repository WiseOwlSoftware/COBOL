      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p2-3
      *> rules: [2002-GR-8.5.1.5.5-p2, 2014-GR-8.5.1.5.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p2: a strongly-typed group whose first item
      *> is an object reference. The group is as long as its two
      *> items, so no slack precedes the first item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OT TYPEDEF STRONG.
           05  OT-O USAGE OBJECT REFERENCE.
           05  OT-X PIC X.
       01  O1 TYPE OT.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(O1)
               = FUNCTION BYTE-LENGTH(OT-O OF O1) + 1
               DISPLAY "OBJ COINCIDENT"
           ELSE
               DISPLAY "OBJ SLACK"
           END-IF
           STOP RUN.
