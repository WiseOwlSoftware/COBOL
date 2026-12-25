      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-14-2
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> Each symbol of a list is checked: of the valid contents one
      *> position alone is changed, the comma of 9,999.99 to a point
      *> (COMMA) and its point to a comma (POINT), and the item of that
      *> position alone has an error on format.
      *> §2002:13.16.38.3 GR14 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSYM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  F-A   PIC AAA.
           05  F-9   PIC 999.
           05  F-S   PIC S99 SIGN LEADING SEPARATE.
           05  F-B   PIC XBX.
           05  F-SL  PIC 9/9.
           05  F-CP  PIC 9,999.99.
           05  F-CR  PIC 999CR.
           05  F-AS  PIC **9.
           05  F-CS  PIC $99.
           05  F-PL  PIC +99.
       01  REC-X REDEFINES REC PIC X(37).
       01  ST.
           05  S-A  PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-A
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-A.
           05  S-9  PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-9
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-9.
           05  S-S  PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-S
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-S.
           05  S-B  PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-B
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-B.
           05  S-SL PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-SL
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-SL.
           05  S-CP PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-CP
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-CP.
           05  S-CR PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-CR
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-CR.
           05  S-AS PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-AS
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-AS.
           05  S-CS PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-CS
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-CS.
           05  S-PL PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
                  FOR F-PL
               VALIDATE-STATUS IS "." WHEN NO ERROR ON FORMAT
                  FOR F-PL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "?" TO ST
           MOVE "ABC123+12A B1/21,234.56123CR**5$12+12" TO REC-X
           VALIDATE REC
           DISPLAY "GOOD " ST
           MOVE ALL "?" TO ST
           MOVE "AB11A2X12AXB1-21.234,56123XX005#12*12" TO REC-X
           VALIDATE REC
           DISPLAY "BAD  " ST
           MOVE ALL "?" TO ST
           MOVE "ABC123+12A B1/21.234.56123CR**5$12+12" TO REC-X
           VALIDATE REC
           DISPLAY "COMMA" ST
           MOVE ALL "?" TO ST
           MOVE "ABC123+12A B1/21,234,56123CR**5$12+12" TO REC-X
           VALIDATE REC
           DISPLAY "POINT" ST
           STOP RUN.
