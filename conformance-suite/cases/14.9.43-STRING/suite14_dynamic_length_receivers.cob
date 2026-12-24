*>--- conformance-case
*> id: suite14_dynamic_length_receivers
*> rules: [GR-14.9.43.4-7, GR-14.9.48.4-11, SR-8.5.1.11.3-p1,
*>    2014-GR-8.5.1.8.2-p1, 2014-GR-14.9.1.3-6, 2014-GR-14.9.39.3-7,
*>    2014-GR-14.9.39.3-9]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
      *> A dynamic-length elementary item as the receiving item of
      *> UNSTRING, ACCEPT and STRING (§2014:8.5.1.8.2, §2023:8.5.1.10.4).
      *> UNSTRING and ACCEPT follow the rules of MOVE, so the length
      *> becomes the length of what is moved: 2 for AB, 1 for the
      *> delimiter, 1 for the day of the week, 6 for the date.
      *> STRING changes only the character positions it stores into
      *> (§2023:14.9.43.4 GR7): two of the eight of D5, which holds eight
      *> characters before.
      *> The size an item has for STRING while it holds fewer characters
      *> than its limit is not stated, so no such STRING is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DLRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(11) VALUE "AB,CDEFGHIJ".
       01 D1 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D2 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D4 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D5 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 L  PIC 99.
       01 L2 PIC 99.
       01  L-E PIC Z9.
       01  L2-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING WS-S DELIMITED BY "," INTO D1 DELIMITER IN D2
           MOVE FUNCTION LENGTH(D1) TO L
           MOVE FUNCTION LENGTH(D2) TO L2
           MOVE L TO L-E
           MOVE L2 TO L2-E
           DISPLAY "UNS  [" D1 "] " L-E " [" D2 "] " L2-E
           ACCEPT D4 FROM DAY-OF-WEEK
           MOVE FUNCTION LENGTH(D4) TO L
           MOVE L TO L-E
           DISPLAY "ACC  " L-E
           ACCEPT D4 FROM DATE
           MOVE FUNCTION LENGTH(D4) TO L
           MOVE L TO L-E
           DISPLAY "ACC  " L-E
           MOVE "ABCDEFGH" TO D5
           STRING "XY" DELIMITED BY SIZE INTO D5
           MOVE FUNCTION LENGTH(D5) TO L
           MOVE L TO L-E
           DISPLAY "STR1 [" D5 "] " L-E
           STOP RUN.
