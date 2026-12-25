*>--- conformance-case
*> id: pb77_move_past_the_carrier
*> rules: [GR-12.3.6.4-4, GR-14.6.8.2-1, GR-14.6.8.2-2, GR-14.6.8.2-4,
*>    GR-14.6.13.1.3-8, DOC-A.1-70, 2014-GR-14.6.8.1-4, 2014-DOC-A.1-63,
*>    2014-GR-14.6.8.1-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*>---
      *> PB77 - a value wider than the receiver lands its LOW-ORDER digits in a MOVE, and a checked store leaves
      *> the receiver alone. §2002:14.5.8 GR1a: the data "is moved to the receiving digit positions with zero fill or
      *> truncation on either end as required" - there is no size error in a MOVE. NUMVAL returns "the numeric value
      *> represented by argument-1" (§2002:15.54.3 RV1), so its 31-digit value lands its low five digits in PIC 9(5).
      *> With ON SIZE ERROR, a result too large for the receiver leaves it unchanged: "the content of that resultant
      *> identifier is not changed" (§2002:14.6.4 GRL2.2), whatever approximation NUMVAL-F or a FLOAT-LONG item
      *> carries, since every approximation of 5E+30, 1.0E+20 or 2.5E+20 exceeds 99999.
      *> Not shown: the low-order digits of NUMVAL-F, which under native arithmetic returns "an approximation of the
      *> numeric value represented by argument-1" (§2002:15.56.3 RV2), or of a FLOAT-LONG item, held in the
      *> implementor's floating-point format (§2002:13.16.58.3 GR12); and a COMPUTE without SIZE ERROR whose result
      *> exceeds the receiver, which sets the fatal EC-SIZE-TRUNCATION (§2002:14.6.4 GRL3.3), the receiver then
      *> being the implementor's (§2002:14.5.12.1.2 GR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB77MOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC 9(5).
       01 D40  USAGE FLOAT-LONG VALUE 1.0E+20.
       01 DN   USAGE FLOAT-LONG VALUE -2.5E+20.
       01  X5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
      *> NUMVAL's 31-digit value moved to PIC 9(5): the low five digits are 78901
           MOVE FUNCTION NUMVAL("1234567890123456789012345678901") TO X5
           MOVE X5 TO X5-E
           DISPLAY "NV-X5=" X5-E
      *> --- the CHECKED landing: the size error fires and the receiver is left alone ---
           MOVE 1 TO X5
           COMPUTE X5 = FUNCTION NUMVAL-F("5E+30")
               ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-NVF=YES X5=" X5-E
               NOT ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-NVF=NO X5=" X5-E
           END-COMPUTE
           COMPUTE X5 = D40
               ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-D40=YES X5=" X5-E
               NOT ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-D40=NO X5=" X5-E
           END-COMPUTE
           COMPUTE X5 = FUNCTION ABS(DN)
               ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-ABS=YES X5=" X5-E
               NOT ON SIZE ERROR
               MOVE X5 TO X5-E
               DISPLAY "SIZE-ABS=NO X5=" X5-E
           END-COMPUTE
           STOP RUN.
