      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5723_search_next_sentence_archaic
      *> rules: [2002-FMT-14.8.34.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.1 Format 1 allows NEXT SENTENCE in place of
      *>   the imperative statement of the AT END and WHEN phrases.
      *> §2002:G.1 item 3 lists the phrase in the SEARCH statement as
      *>   archaic and §2002:3.1.10 requires the optional warning
      *>   (cite.py OK): WiseOwl gives COBOL0903 at the phrase
      *>   (wiseowl/diagnostics/pb5723_search_next_sentence_archaic.json).
      *> DERIVATION: TK (1) = 0 satisfies the WHEN, so NEXT SENTENCE
      *>   transfers control past the next separator period, so the
      *>   AT END phrase's DISPLAY "END" does not run.
      *>   Output: DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5723SR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE OCCURS 3 INDEXED BY TI.
             10 TK PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET TI TO 1
           SEARCH TE AT END DISPLAY "END"
               WHEN TK (TI) = 0 NEXT SENTENCE.
           DISPLAY "DONE"
           GOBACK.
       END PROGRAM PB5723SR.
      *>--- test
      *> id: g2-search-identifier-1-no-indexed
      *> rules: [2002-SR-14.8.34.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1's OCCURS has no INDEXED phrase: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           SEARCH NE VARYING N
               AT END DISPLAY "NOT-FOUND"
               WHEN NE(N) = "B" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: g2-search-identifier-1-refmod
      *> rules: [2002-SR-14.8.34.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1 reference modified: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
           SEARCH E(1:1)
               AT END DISPLAY "NOT-FOUND"
               WHEN E(OX, IX) = "E" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: g2-search-identifier-1-subscripted
      *> rules: [2002-SR-14.8.34.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1 subscripted (an enclosing subscript): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
           SEARCH E(OX)
               AT END DISPLAY "NOT-FOUND"
               WHEN E(OX, IX) = "E" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: g2-search-nested-unsubscripted
      *> rules: [2002-SR-14.8.34.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase." The
      *> granted form for a table inside another table: SEARCH E with
      *> E unsubscripted; the outer occurrence comes from the WHEN
      *> subscripts (§2002:14.8.34.3 GR1 "each appropriate subscript
      *> shall be set to the desired value before the SEARCH statement
      *> is executed"), and only IX is varied ("only the setting of an
      *> index associated with identifier-1 ... is modified").
      *> ROW(1) = "ABC", ROW(2) = "DEF". With OX = 2, IX = 1:
      *>   "E" is E(2, 2): FOUND OX=2 IX=2.
      *>   "B" is only in ROW(1): row 2 is searched, AT END, OX=2.
      *> Fails if the unsubscripted nested form is refused at 2002, if
      *> the search ignores the WHEN outer subscript (row 1 would give
      *> IX=2 for "B"), or if SEARCH alters OX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SCH01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 N1 PIC 9.
       01 N2 PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
           SEARCH E
               AT END DISPLAY "NOT-FOUND E"
               WHEN E(OX, IX) = "E"
                   SET N1 TO OX
                   SET N2 TO IX
                   DISPLAY "FOUND OX=" N1 " IX=" N2
           END-SEARCH.
           SET IX TO 1.
           SEARCH E
               AT END
                   SET N1 TO OX
                   DISPLAY "AT END B OX=" N1
               WHEN E(OX, IX) = "B"
                   SET N2 TO IX
                   DISPLAY "FOUND B IX=" N2
           END-SEARCH.
           GOBACK.
       END PROGRAM G2SCH01.
      *>--- test
      *> id: pb6488-s2-search-id1-2002
      *> rules: [2002-SR-14.8.34.2-1]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-search-identifier-1-no-indexed, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1's OCCURS has no INDEXED phrase: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SEARCHID12002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           SEARCH NE VARYING N
               AT END DISPLAY "NOT-FOUND"
               WHEN NE(N) = "B" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-search-refmod-2002
      *> rules: [2002-SR-14.8.34.2-1]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-search-identifier-1-refmod, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.34.2 SR1 - "Identifier-1 shall not be subscripted
      *> or reference modified and its data description entry shall
      *> contain an OCCURS clause including an INDEXED phrase."
      *> Leg: identifier-1 reference modified: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SEARCHREFMOD2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDEF".
          05 ROW OCCURS 2 INDEXED BY OX.
             10 E PIC X OCCURS 3 INDEXED BY IX.
       01 U VALUE "ABC".
          05 NE PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SET OX TO 2.
           SET IX TO 1.
           SEARCH E(1:1)
               AT END DISPLAY "NOT-FOUND"
               WHEN E(OX, IX) = "E" DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: g2-search-varying-cd
      *> rules: [2002-SR-14.8.34.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR3 - "Identifier-2 shall reference a data
      *> item whose usage is index or a data item that is an integer."
      *> Here identifier-1 and identifier-2 sit in a record under an
      *> output CD (§2002:A.1.2.2 SR9 "Record description entries
      *> subordinate to an output CD entry implicitly redefine the
      *> record area established by the output CD entry"), a reach the
      *> 2023 text has no CD for. The CD facility is obsolete (COBOL0903
      *> warning, not an error).
      *> §2002:14.8.34.3 GR3b.2: an integer identifier-2 "is incremented
      *> by the value one at the same time as the search index is
      *> incremented"; GR3b1: an index data item "is incremented by the
      *> same amount as, and at the same time as, the search index".
      *>   CD table A,B,C, CN = 1, CI = 1: B at 2 -> C-FOUND B CN=02.
      *>   WS table X,Y,Z, CD CN = 1: Z at 3 -> W-FOUND Z CN=03.
      *>   CD table, CD index data item CX set from CI = 1: C at 3,
      *>   CX followed the search index -> X-FOUND C CX=3.
      *> Fails if a CD-record identifier-2 is refused, or is not stepped
      *> with the search index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WTAB.
          05 WE OCCURS 3 TIMES INDEXED BY WI.
             10 WV PIC X.
       01 N PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CN PIC 99.
          05 CX USAGE INDEX.
          05 CTAB OCCURS 3 TIMES INDEXED BY CI.
             10 CV PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "A" TO CV(1) MOVE "B" TO CV(2) MOVE "C" TO CV(3)
           MOVE "X" TO WV(1) MOVE "Y" TO WV(2) MOVE "Z" TO WV(3)
           SET CI TO 1
           MOVE 1 TO CN
           SEARCH CTAB VARYING CN
             AT END DISPLAY "C-NOT FOUND"
             WHEN CV(CI) = "B" DISPLAY "C-FOUND " CV(CI) " CN=" CN
           END-SEARCH
           SET WI TO 1
           MOVE 1 TO CN
           SEARCH WE VARYING CN
             AT END DISPLAY "W-NOT FOUND"
             WHEN WV(WI) = "Z" DISPLAY "W-FOUND " WV(WI) " CN=" CN
           END-SEARCH
           SET CI TO 1
           SET CX TO CI
           SEARCH CTAB VARYING CX
             AT END DISPLAY "X-NOT FOUND"
             WHEN CV(CI) = "C"
               SET CI TO CX
               SET N TO CI
               DISPLAY "X-FOUND " CV(CI) " CX=" N
           END-SEARCH
           GOBACK.
       END PROGRAM G2SRC02.
      *>--- test
      *> id: g2-search-varying-cd-noninteger
      *> rules: [2002-SR-14.8.34.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR3 - "Identifier-2 shall reference a data
      *> item whose usage is index or a data item that is an integer.
      *> Identifier-2 shall not be subscripted by the first or only
      *> index-name specified in the INDEXED phrase in the OCCURS
      *> clause specified in the data description entry for
      *> identifier-1." Operands in a record under an output CD.
      *> Leg: identifier-2 CN PIC 9V9 in the CD record is not an integer: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CN PIC 9V9.
          05 CTAB OCCURS 3 TIMES INDEXED BY CI.
             10 CV PIC X.
             10 CK PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET CI TO 1
           SEARCH CTAB VARYING CN
             WHEN CV(CI) = "B" DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
      *>--- test
      *> id: g2-search-varying-cd-self-subscript
      *> rules: [2002-SR-14.8.34.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR3 - "Identifier-2 shall reference a data
      *> item whose usage is index or a data item that is an integer.
      *> Identifier-2 shall not be subscripted by the first or only
      *> index-name specified in the INDEXED phrase in the OCCURS
      *> clause specified in the data description entry for
      *> identifier-1." Operands in a record under an output CD.
      *> Leg: identifier-2 CK(CI) is subscripted by CI, the first index-name of identifier-1: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CN PIC 9V9.
          05 CTAB OCCURS 3 TIMES INDEXED BY CI.
             10 CV PIC X.
             10 CK PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET CI TO 1
           SEARCH CTAB VARYING CK(CI)
             WHEN CV(CI) = "B" DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
      *>--- test
      *> id: g2-search-all-cd-no-key
      *> rules: [2002-SR-14.8.34.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR5 - "The OCCURS clause associated with identifier-1 shall contain the KEY phrase."
      *> Leg: SEARCH ALL of CTAB (CD record, OCCURS with no KEY): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRN06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CTAB OCCURS 3 TIMES INDEXED BY CI.
             10 CK PIC 9.
          05 CT2 OCCURS 3 TIMES ASCENDING KEY K1 K2 INDEXED BY CJ.
             10 K1 PIC 9.
             10 K2 PIC 9.
                88 K2-TWO VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO CK(1) MOVE 2 TO CK(2) MOVE 3 TO CK(3)
           SEARCH ALL CTAB WHEN CK(CI) = 2 DISPLAY "X" END-SEARCH
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-search-all-nokey-2002
      *> rules: [2002-SR-14.8.34.2-5]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-search-all-cd-no-key, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.34.2 SR5 - "The OCCURS clause associated with identifier-1 shall contain the KEY phrase."
      *> Leg: SEARCH ALL of CTAB (CD record, OCCURS with no KEY): refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SEARCHALLNOKEY2002.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CREC.
          05 CTAB OCCURS 3 TIMES INDEXED BY CI.
             10 CK PIC 9.
          05 CT2 OCCURS 3 TIMES ASCENDING KEY K1 K2 INDEXED BY CJ.
             10 K1 PIC 9.
             10 K2 PIC 9.
                88 K2-TWO VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO CK(1) MOVE 2 TO CK(2) MOVE 3 TO CK(3)
           SEARCH ALL CTAB WHEN CK(CI) = 2 DISPLAY "X" END-SEARCH
           STOP RUN.
