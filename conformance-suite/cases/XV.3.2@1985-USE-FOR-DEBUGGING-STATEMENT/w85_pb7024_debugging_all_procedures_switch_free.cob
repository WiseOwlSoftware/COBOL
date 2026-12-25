      *>--- conformance-case
      *> id: w85_pb7024_debugging_all_procedures_switch_free
      *> rules: [1985-SR-XV.3.2.3-7, 1985-SR-XV.3.2.3-8,
      *>    1985-SR-XV.3.2.3-12, 1985-GR-XV.1.2-p1,
      *>    1985-FMT-XV.3.2.2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): the legal forms of
      *> the ALL PROCEDURES and identifier phrases of USE FOR
      *> DEBUGGING are accepted.
      *>   SR7 "The ALL PROCEDURES phrase can appear only once in a
      *>     program": DBG1 names it, no other statement does.
      *>   SR8 "When the ALL PROCEDURES phrase is specified,
      *>     procedure-name-1 must not be specified in any USE FOR
      *>     DEBUGGING statement": the only other statement, DBG2,
      *>     names the identifier EL (ALL REFERENCES OF EL).
      *>   SR12 "Identifier-1 must not be reference modified": EL is
      *>     named whole.
      *> The ALL PROCEDURES operand of the general format
      *> (§1985:XV.3.2.2) is written in DBG1, and "Debug level 1
      *> provides a basic debugging capability including the ability
      *> to specify selective procedure monitoring." (§1985:XV.1.2
      *> p1).
      *> DBG3 leaves out the optional words of the format: FOR and ON,
      *> and of ALL REFERENCES OF the word OF (W-1), the word REFERENCES
      *> (W-2) and both (W-3).
      *> Whether the debugging sections run is the object time
      *> switch's, which "cannot be addressed in the program; it is
      *> controlled outside the COBOL environment" (§1985:XV.1.3.4).
      *> So the sections write only SEEN, which nothing shows, and
      *> the line below is the same with the switch on or off: the
      *> syntax rules are kept at compile time either way. OUT-E
      *> edits the 7 as a space and 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEEN  PIC X(30) VALUE SPACES.
       01  OUT-E PIC Z9.
       01  W-1 PIC X VALUE "A".
       01  W-2 PIC X VALUE "B".
       01  W-3 PIC X VALUE "C".
       01  TB.
           05 EL PIC 9 OCCURS 2 TIMES VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON ALL PROCEDURES.
       D1-BODY.
           MOVE DEBUG-NAME TO SEEN.
       DBG2 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF EL.
       D2-BODY.
           MOVE DEBUG-NAME TO SEEN.
       DBG3 SECTION.
           USE DEBUGGING ALL REFERENCES W-1 ALL OF W-2 ALL W-3.
       D3-BODY.
           MOVE DEBUG-NAME TO SEEN.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           MOVE 7 TO EL(1).
           MOVE EL(1) TO OUT-E.
           DISPLAY OUT-E.
           DISPLAY W-1 W-2 W-3.
           STOP RUN.
