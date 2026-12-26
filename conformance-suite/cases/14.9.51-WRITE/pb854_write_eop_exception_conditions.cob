*>--- conformance-case
*> id: pb854_write_eop_exception_conditions
*> rules: [GR-14.9.51.4-27, 2014-GR-14.9.47.3-24,
*>    2014-GR-14.6.12.1.5-T14.36, 2002-GR-14.8.47.3-23, GR-9.1.12-p1]
*> accept: {from: 2002}
*> requires: [A.3-37, A.3-46, A.4.11]
*> source-format: free
*>---
       >>TURN EC-I-O-EOP EC-I-O-EOP-OVERFLOW CHECKING ON
      *> kb/Work PB854 -- §2023:14.9.51.4 GR27a's two exception conditions
      *> are SET TO EXIST by an end-of-page WRITE, and GR27 b)-d) route
      *> them: to the END-OF-PAGE phrase when it is specified, otherwise
      *> to the applicable USE declarative.
      *>
      *> THE RULES.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   end-of-page condition was caused by the action in General rule
      *>   26a, the EC-I-O-EOP-OVERFLOW exception condition is set to
      *>   exist."                            -> OK  §2023:14.9.51.4 GR27a
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   END-OF-PAGE phrase is not specified, and there is an applicable
      *>   USE declarative, control is transferred to that declarative."
      *>                                      -> OK  §2023:14.9.51.4 GR27d
      *>   python scripts/spec/cite.py --check 14.9.51.4 "If the
      *>   END-OF-PAGE phrase is specified, control is transferred to
      *>   imperative-statement-1."           -> OK  §2023:14.9.51.4 GR27b
      *>
      *> THE PAGE. LINAGE IS 4 LINES WITH FOOTING AT 2: OPEN OUTPUT sets
      *> LINAGE-COUNTER to 1 (§2023:13.18.34.4 GR7d); each plain WRITE is a
      *> one-line advance (§2023:14.9.51.4 GR25, §2023:13.18.34.4 GR7c.3),
      *> and W3 advances two lines.
      *>   W1 -> counter 2: in the footing area, GR26 b) -> EC-I-O-EOP
      *>   W2 -> counter 3: in the footing area, GR26 b) -> EC-I-O-EOP
      *>   W3 -> 5 exceeds the page body: overflow, GR26 a), counter 1
      *>         -> EC-I-O-EOP-OVERFLOW
      *>   W4 -> counter 2: GR26 b) -> EC-I-O-EOP
      *>   W5 (AT END-OF-PAGE phrase) -> counter 3: GR26 b); the PHRASE
      *>         runs (b)) and the declarative does NOT (d) is "If the
      *>         END-OF-PAGE phrase is not specified") -- but the
      *>         condition still EXISTS (a)), so EXCEPTION-STATUS inside
      *>         the phrase names it.
      *>   The file is opened again, so the counter is 1:
      *>   W6 -> counter 2: GR26 b) -> EC-I-O-EOP, the declarative
      *>   W7 (AT EOP, the short word) -> counter 3: GR26 b); the PHRASE
      *>         runs, as in W5, and the declarative does not
      *>   No WRITE stops on line 4, the page size, where GR26 a) and b)
      *>   do not agree.
      *>
      *> "the WRITE statement is successful" (GR27): the I-O status is
      *> 00 after the overflow of W3 and after the footing of W5. A
      *> WRITE that end-of-page makes unsuccessful, or that sets no
      *> status, shows another one.
      *>
      *> WHY EACH LEG CAN FAIL. With no mask bit (the defect), no
      *> DECL line prints and EXCEPTION-STATUS is spaces; with the two
      *> arms confused, W3 prints DECL-EOP; with the phrase not taking
      *> precedence, a DECL line prints before PHRASE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB854EOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb854.prt" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 4 LINES WITH FOOTING AT 2.
       01 PREC PIC X(8).
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 FS PIC XX.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP.
       D1P.
           DISPLAY "DECL-EOP " FUNCTION EXCEPTION-STATUS.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-EOP-OVERFLOW.
       D2P.
           DISPLAY "DECL-OVF " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRTF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 4
               MOVE N TO N-E
               DISPLAY "W" N-E
               MOVE "XX" TO FS
               IF N = 3
                   WRITE PREC FROM "LINE" AFTER ADVANCING 2 LINES
                   DISPLAY "STATUS " FS
               ELSE
                   WRITE PREC FROM "LINE"
               END-IF
           END-PERFORM
           DISPLAY "W5"
           MOVE "XX" TO FS
           WRITE PREC FROM "EOPPH" AT END-OF-PAGE
               DISPLAY "PHRASE " FUNCTION EXCEPTION-STATUS END-WRITE
           DISPLAY "STATUS " FS
           CLOSE PRTF
           OPEN OUTPUT PRTF
           DISPLAY "W6"
           WRITE PREC FROM "LINE"
           DISPLAY "W7"
           WRITE PREC FROM "EOPP2" AT EOP
               DISPLAY "PHRASE " FUNCTION EXCEPTION-STATUS END-WRITE
           CLOSE PRTF
           STOP RUN.
