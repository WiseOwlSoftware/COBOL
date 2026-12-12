      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1153_counter_register_character_image
      *> rules: [GR-8.4.3.14.4-1, GR-8.4.3.15.4-1, FMT-8.4.3.1.2, 1985-GR-XIII.3.5.5-1, 1985-GR-XIII.3.5.6-1]
      *> accept: [85]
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
           EXIT PROGRAM.
       END PROGRAM PB1153CRI.
      *>--- test
      *> id: pb578_advancing_page_eop_overflow
      *> rules: [GR-8.4.3.14.4-2, GR-13.18.34.4-7, GR-14.9.51.4-27]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-I-O-EOP-OVERFLOW CHECKING ON
      *> kb/Work PB578 -- the implicit-increment sentence of ISO
      *> §2023:13.18.34.4 GR7c 1, made observable.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "During the
      *>   resetting of LINAGE-COUNTER to the value one, the value of
      *>   LINAGE-COUNTER is implicitly incremented to exceed the value
      *>   specified by integer-1 or the data item referenced by
      *>   data-name-1."
      *>                       -> OK  §2023:13.18.34.4 GR7c 1.
      *> A counter past the page size is §2023:14.9.51.4 GR26a's trigger:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "This occurs
      *>   when the associated LINAGE-COUNTER is equal to or exceeds the
      *>   page size."           -> OK  §2023:14.9.51.4 GR26
      *> and GR27 names what that end-of-page condition sets to exist:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   end-of-page condition was caused by the action in General
      *>   rule 26a, the EC-I-O-EOP-OVERFLOW exception condition is set
      *>   to exist."            -> OK  §2023:14.9.51.4 GR27
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   END-OF-PAGE phrase is not specified, and there is an
      *>   applicable USE declarative, control is transferred to that
      *>   declarative."         -> OK  §2023:14.9.51.4 GR27
      *> So every WRITE ADVANCING PAGE on a logical page enters the
      *> EC-I-O-EOP-OVERFLOW declarative, AFTER the successful write
      *> ("the WRITE statement is successful and then the following
      *> actions take place", GR27), when the counter already reads one
      *> on the next page. docs/CONFORMANCE.md §4 "DETERMINATION --
      *> WRITE ADVANCING PAGE on a logical page is a page overflow".
      *>
      *> LPA, page size 5, no FOOTING phrase:
      *> A-W1  a plain WRITE: counter 2, no end-of-page, no declarative.
      *> A-W2  AFTER ADVANCING PAGE: DECL-OVF EC-I-O-EOP-OVERFLOW 001.
      *> A-W3  BEFORE ADVANCING PAGE: the same.
      *> A-W4  AFTER ADVANCING 1 LINE: counter 2, no declarative.
      *>
      *> LPB -- THE MID-STATEMENT READ the note asked about. The page
      *> size operand is re-read during WRITE ADVANCING PAGE (GR6 b) 2)
      *> and 0 violates GR6 b)'s first value rule:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "it continues
      *>   with the statement following the WRITE statement; the
      *>   LINAGE-COUNTER is set to 0 and remains at that value until
      *>   the file is closed"   -> OK  §2023:13.18.34.4 GR6b 2.
      *> The USE procedure runs after the standard I-O exception
      *> routine, so after the WRITE's own I-O operation:
      *>   python scripts/spec/cite.py --check 14.9.49.4 "the procedures
      *>   associated with a USE statement are executed after completion
      *>   of the standard input-output exception routine"
      *>                       -> OK  §2023:14.9.49.4 GR6
      *> and the counter it reads is GR6 b) 2's 0, never the transient
      *> value GR7 c) 1 passes through (the pb526_linage_ec_condition
      *> twin of the overflow arm reads the same 0). The violated WRITE
      *> is unsuccessful, so no end-of-page condition and no DECL-OVF:
      *> B-W1  a plain WRITE: counter 2.
      *> B-W2  USE-B FS=90 LC=000, then B-W2 FS=90 LC=000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB578EOV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPA ASSIGN TO "pb578eova.prt".
           SELECT LPB ASSIGN TO "pb578eovb.prt"
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD LPA LINAGE IS 5 LINES.
       01 A-REC PIC X(4).
       FD LPB LINAGE IS WS-SZ LINES.
       01 B-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SZ PIC 9(3) VALUE 3.
       01 FS-B  PIC XX   VALUE "??".
       01 WS-EC PIC X(19).
       01 LA    PIC 9(3).
       01 LB    PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       D-OVF-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "DECL-OVF " WS-EC " " LA.
       D-B SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LPB.
       D-B-P.
           MOVE LINAGE-COUNTER OF LPB TO LB.
           DISPLAY "USE-B FS=" FS-B " LC=" LB.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT LPA.
           MOVE "A1" TO A-REC.
           WRITE A-REC.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W1 " LA.
           MOVE "A2" TO A-REC.
           WRITE A-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W2 " LA.
           MOVE "A3" TO A-REC.
           WRITE A-REC BEFORE ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W3 " LA.
           MOVE "A4" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W4 " LA.
           CLOSE LPA.
           OPEN OUTPUT LPB.
           MOVE "B1" TO B-REC.
           WRITE B-REC.
           MOVE LINAGE-COUNTER OF LPB TO LB.
           DISPLAY "B-W1 FS=" FS-B " LC=" LB.
           MOVE 0 TO WS-SZ.
           MOVE "B2" TO B-REC.
           WRITE B-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF LPB TO LB.
           DISPLAY "B-W2 FS=" FS-B " LC=" LB.
           CLOSE LPB.
           GOBACK.
       END PROGRAM PB578EOV.
      *>--- test
      *> id: pb578_advancing_page_overflow_85
      *> rules: [GR-8.4.3.14.4-2, GR-13.18.34.4-7, GR-14.9.51.4-28]
      *> accept: [85]
      *>---
      *> kb/Work PB578 -- WRITE ADVANCING PAGE on a logical page IS A
      *> PAGE OVERFLOW, so the end-of-page condition occurs and a NOT
      *> END-OF-PAGE imperative does not run.
      *>
      *> THE RULE CHAIN, VERBATIM:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "During the
      *>   resetting of LINAGE-COUNTER to the value one, the value of
      *>   LINAGE-COUNTER is implicitly incremented to exceed the value
      *>   specified by integer-1 or the data item referenced by
      *>   data-name-1."
      *>                       -> OK  §2023:13.18.34.4 GR7c 1.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "This occurs
      *>   when the associated LINAGE-COUNTER is equal to or exceeds the
      *>   page size."           -> OK  §2023:14.9.51.4 GR26  (arm a)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If, during the
      *>   successful execution of a WRITE statement with the NOT
      *>   END-OF-PAGE phrase, the end-of-page condition does not occur"
      *>                       -> OK  §2023:14.9.51.4 GR28
      *> The counter passes the page size while it is reset, which is
      *> GR26 a)'s trigger, so GR28's NOT arm is not taken. The phrase
      *> itself is legal beside ADVANCING PAGE: SR18 bars the
      *> END-OF-PAGE phrase (GR27 b)'s imperative-statement-1), and
      *> SR19 names it and the NOT END-OF-PAGE phrase separately:
      *>   python scripts/spec/cite.py --check 14.9.51.3 "If the
      *>   END-OF-PAGE or the NOT END-OF-PAGE phrase is specified, the
      *>   LINAGE clause shall be specified in the file description
      *>   entry associated with the write file."
      *>                       -> OK  §2023:14.9.51.3 SR19
      *> docs/CONFORMANCE.md §4 "DETERMINATION -- WRITE ADVANCING PAGE
      *> on a logical page is a page overflow".
      *>
      *> EXPECTED, from the rules (page size 5, no FOOTING phrase):
      *> W1  OPEN OUTPUT set the counter to one (GR7 d); AFTER
      *>     ADVANCING 1 LINE adds one (GR7 c) 2): 2 fits the page
      *>     body, no end-of-page, so the NOT arm runs: W1 NOT-EOP, 2.
      *> W2  AFTER ADVANCING PAGE: overflow, the NOT arm does not run;
      *>     the counter is one on the next page (GR7 c) 1): W2   1.
      *> W3  BEFORE ADVANCING PAGE: the same: W3   1.
      *> W4  a plain WRITE adds one (GR7 c) 3) and fits: W4 NOT-EOP,
      *>     2 -- the NOT arm is live, so W2/W3's silence is the
      *>     end-of-page condition and not a dead branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB578P85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb578p85.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LC PIC 9(3).
       01  LC-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           MOVE "AAAA" TO P-REC.
           WRITE P-REC AFTER ADVANCING 1 LINE
               NOT AT END-OF-PAGE DISPLAY "W1 NOT-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "W1 " LC-E.
           MOVE "BBBB" TO P-REC.
           WRITE P-REC AFTER ADVANCING PAGE
               NOT AT END-OF-PAGE DISPLAY "W2 NOT-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "W2 " LC-E.
           MOVE "CCCC" TO P-REC.
           WRITE P-REC BEFORE ADVANCING PAGE
               NOT AT EOP DISPLAY "W3 NOT-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "W3 " LC-E.
           MOVE "DDDD" TO P-REC.
           WRITE P-REC
               NOT AT END-OF-PAGE DISPLAY "W4 NOT-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER TO LC.
           MOVE LC TO LC-E
           DISPLAY "W4 " LC-E.
           CLOSE LPF.
           EXIT PROGRAM.
       END PROGRAM PB578P85.
