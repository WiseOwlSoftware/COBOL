      *>--- conformance-case
      *> id: pb1153_counter_register_character_image
      *> rules: [GR-8.4.3.14.4-1, GR-8.4.3.15.4-1, FMT-8.4.3.1.2,
      *>    1985-GR-XIII.3.5.5-1, 1985-GR-XIII.3.5.6-1,
      *>    2014-GR-8.4.2.14.3-2, 2014-GR-8.4.2.14.3-1,
      *>    2014-GR-8.4.2.15.3-1]
      *> accept: [85, 2002, 2014]
      *> requires: [A.4.11, intrinsic-function-module]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test pins the character image of LINE-COUNTER and PAGE-COUNTER (ten digits, an
      *> unsigned binary integer), WiseOwl's documented description of them; the standard fixes no usage for a counter
      *> register, and DISPLAYing one is a numeric DISPLAY: "Any conversion of data required between literal-1 or the
      *> data item referenced by identifier-1 and the device is defined by the implementor" (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB1153 / PB1199 / PB1318 - LINAGE-COUNTER, LINE-COUNTER and
      *> PAGE-COUNTER are DATA ITEMS: "a temporary unsigned integer data item
      *> of class and category numeric" (ISO 8.4.3.14.4 GR1, 8.4.3.15.4 GR1),
      *> and 8.4.3.15.3 SR1 admits the report counters "in any context where
      *> an integer data item may appear". So every character context - DISPLAY,
      *> MOVE to an alphanumeric item, a STRING sender, a relation with an
      *> alphanumeric operand - and every integer-item context - PERFORM ...
      *> TIMES, FUNCTION LENGTH - takes them like an unsigned integer item.
      *> Their implicit description is the documented one (docs/CONFORMANCE.md,
      *> "the counter registers' declared description"): LINAGE-COUNTER is
      *> PIC 9(d) USAGE DISPLAY, d = the digits of the LINAGE page size
      *> (LINAGE 20 -> 9(2)), so it also takes a STRING sender and a relation
      *> with an alphanumeric operand; LINE-COUNTER and PAGE-COUNTER are
      *> unsigned 32-bit binary integers whose image is 10 digits (kb/Work
      *> PB1746; their STRING and alphanumeric-relation refusals are the
      *> wiseowl cases pb1746-*). Before the fix each character context compiled
      *> clean and aborted at run time ("computed expression in a string
      *> context"), PERFORM PAGE-COUNTER TIMES was refused as not an integer,
      *> and FUNCTION LENGTH(PAGE-COUNTER) was refused as "a numeric literal".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1153CRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1153lpf.txt".
           SELECT RPTF ASSIGN TO "pb1153rpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 20 LINES.
       01 P-REC PIC X(10).
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WLENGTH1           PIC 9.
       01 WX4  PIC X(4).
       01 WX20 PIC X(20).
       01 W2   PIC X(2) VALUE "02".
       01 K    PIC 9 VALUE 0.
       01  LINAGE-COUNTER-E PIC Z9.
       01  LINAGE-COUNTER-E1 PIC Z9.
       01  WLENGTH1-E PIC X.
       01  K-E PIC X.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 2
             LAST DETAIL 8 FOOTING 9.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN.
      *> LINAGE-COUNTER: 1 at OPEN OUTPUT, 2 after one WRITE without
      *> ADVANCING (13.18.34.4 GR7); its image is 9(2).
           OPEN OUTPUT LPF.
           MOVE "AA" TO P-REC.
           WRITE P-REC.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "LNC=" LINAGE-COUNTER-E.
           MOVE LINAGE-COUNTER OF LPF TO LINAGE-COUNTER-E1
           DISPLAY "LNC-OF=" LINAGE-COUNTER-E1.
           MOVE LINAGE-COUNTER TO WX4.
           DISPLAY "LNC-MOVE=[" WX4 "]".
           MOVE SPACES TO WX20.
           STRING "L" LINAGE-COUNTER DELIMITED BY SIZE INTO WX20.
           DISPLAY "LNC-STRING=[" WX20 "]".
           IF LINAGE-COUNTER = W2
               DISPLAY "LNC-REL=EQ"
           ELSE
               DISPLAY "LNC-REL=NE".
           COMPUTE WLENGTH1 = FUNCTION LENGTH(LINAGE-COUNTER)
           MOVE WLENGTH1 TO WLENGTH1-E
           DISPLAY "LNC-LENGTH=" WLENGTH1-E.
           CLOSE LPF.
      *> PAGE-COUNTER is 1 after INITIATE; LINE-COUNTER is the line of the
      *> detail just printed, 2 (FIRST DETAIL 2). Their image is 10 digits.
           OPEN OUTPUT RPTF.
           INITIATE R1.
           GENERATE D1.
           DISPLAY "PC=" PAGE-COUNTER.
           DISPLAY "LC=" LINE-COUNTER OF R1.
      *> A MOVE to a shorter alphanumeric item keeps the leftmost digits
      *> (14.9.25.4 GR6 - the unsigned integer's digit image, truncated on
      *> the right).
           MOVE LINE-COUNTER TO WX4.
           DISPLAY "LC-MOVE4=[" WX4 "]".
           MOVE LINE-COUNTER TO WX20.
           DISPLAY "LC-MOVE20=[" WX20 "]".
           PERFORM PAGE-COUNTER TIMES
               ADD 1 TO K
           END-PERFORM.
           MOVE K TO K-E
           DISPLAY "PC-TIMES=" K-E.
           COMPUTE WLENGTH1 = FUNCTION LENGTH(PAGE-COUNTER)
           MOVE WLENGTH1 TO WLENGTH1-E
           DISPLAY "PC-LENGTH=" WLENGTH1-E.
           TERMINATE R1.
           CLOSE RPTF.
           STOP RUN.
