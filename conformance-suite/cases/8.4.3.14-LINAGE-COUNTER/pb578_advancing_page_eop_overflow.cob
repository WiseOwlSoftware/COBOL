      *>--- conformance-case
      *> id: pb578_advancing_page_eop_overflow
      *> rules: [GR-8.4.3.14.4-2, GR-13.18.34.4-7, GR-14.9.51.4-27,
      *>    2002-GR-8.4.2.13.3-2, 2002-GR-13.16.32.3-7,
      *>    2014-FMT-14.9.47.1, 2014-GR-8.4.2.14.3-2,
      *>    2014-GR-13.18.34.3-7]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21, 2014-A.3-31, 2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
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
      *> (The page size that becomes 0 mid-WRITE is not shown here: the
      *> violated WRITE's status is 90 and what follows an unsuccessful
      *> statement with status 9x is the implementor's.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB578EOV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPA ASSIGN TO "pb578eova.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPA LINAGE IS 5 LINES.
       01 A-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-EC PIC X(19).
       01 LA    PIC 9(3).
       01 LAX REDEFINES LA PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-OVF SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       D-OVF-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "DECL-OVF " WS-EC " " LAX.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT LPA.
           MOVE "A1" TO A-REC.
           WRITE A-REC.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W1 " LAX.
           MOVE "A2" TO A-REC.
           WRITE A-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W2 " LAX.
           MOVE "A3" TO A-REC.
           WRITE A-REC BEFORE ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W3 " LAX.
           MOVE "A4" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           DISPLAY "A-W4 " LAX.
           CLOSE LPA.
           STOP RUN.
