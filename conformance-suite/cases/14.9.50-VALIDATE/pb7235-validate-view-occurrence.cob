      *>--- conformance-case
      *> id: pb7235-validate-view-occurrence
      *> rules: [GR-14.9.50.4-6, GR-14.9.50.4-7, GR-13.18.64.4-3, GR-13.18.17.4-2,
      *>    GR-13.18.18.4-3, GR-13.18.62.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> One occurrence of a table in a BASED record, an EXTERNAL record
      *> and a redefinition of an elementary item is validated: "the value of the subscript or subscripts
      *> shall specify the particular occurrence of the data item to be
      *> processed" (§2023:14.9.50.4 GR7a), so the VARYING counter
      *> holds that occurrence's value (§2023:13.18.64.4 GR3: FROM 1,
      *> 1 added for each later occurrence), V's default is CDE (K)
      *> (§2023:13.18.17.4 GR2), established because V is invalid on
      *> format (GR1a) and moved by the DESTINATION clause
      *> (§2023:13.18.18.4 GR3), and MV of that occurrence is set
      *> (§2023:13.18.62.4 GR4).
      *>   AREA-B = "1A3": VALIDATE T (2): V (2) "A", default CDE (2)
      *>   = 8 to OT (2); MV (2) "E": [080 *E*]. VALIDATE R: OT =
      *>   1, 8, 3 and MV "-E-": [183 -E-].
      *>   The EXTERNAL record holds "4B6": VALIDATE X-T (3): V3 (3)
      *>   "6" valid, to OT (3): [006 **-]; VALIDATE X-T (2): "B",
      *>   default CDE (2) = 8: [086 *E-].
      *>   R2 redefines AREA2 = "4C6": VALIDATE T2 (2): "C", default
      *>   CDE (2) = 8: [080].
      *> (One occurrence of such a table was refused, COBOL7363: kb/Work
      *> PB7235.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235VW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AREA-B PIC X(3).
       01 CODES.
          05 CDE PIC 9 OCCURS 3.
       01 OUT-T.
          05 OT PIC 9 OCCURS 3.
       01 MSGS.
          05 MV PIC X OCCURS 3
                VALIDATE-STATUS "E" WHEN ERROR FOR V
                VALIDATE-STATUS "-" WHEN NO ERROR FOR V.
       01 XMSGS.
          05 XV PIC X OCCURS 3
                VALIDATE-STATUS "E" WHEN ERROR FOR V3
                VALIDATE-STATUS "-" WHEN NO ERROR FOR V3.
       01 AREA2 PIC X(3).
       01 R2 REDEFINES AREA2.
          05 T2 OCCURS 3 VARYING K2.
             10 V2 PIC 9 DEFAULT CDE (K2) DESTINATION OT (K2).
       01 X-R EXTERNAL.
          05 X-T OCCURS 3 VARYING K3.
             10 V3 PIC 9 DEFAULT CDE (K3) DESTINATION OT (K3).
       LINKAGE SECTION.
       01 R BASED.
          05 T OCCURS 3 VARYING K.
             10 V PIC 9 DEFAULT CDE (K) DESTINATION OT (K).
       PROCEDURE DIVISION.
           MOVE "789" TO CODES
           MOVE "1A3" TO AREA-B
           SET ADDRESS OF R TO ADDRESS OF AREA-B
           MOVE ZEROS TO OUT-T
           MOVE ALL "*" TO MSGS
           VALIDATE T (2)
           DISPLAY "[" OUT-T " " MSGS "]"
           VALIDATE R
           DISPLAY "[" OUT-T " " MSGS "]"
           MOVE "4B6" TO X-R
           MOVE ZEROS TO OUT-T
           MOVE ALL "*" TO XMSGS
           VALIDATE X-T (3)
           DISPLAY "[" OUT-T " " XMSGS "]"
           VALIDATE X-T (2)
           DISPLAY "[" OUT-T " " XMSGS "]"
           MOVE "4C6" TO AREA2
           MOVE ZEROS TO OUT-T
           VALIDATE T2 (2)
           DISPLAY "[" OUT-T "]"
           STOP RUN.
