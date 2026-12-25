      *>--- conformance-case
      *> id: pb686_linage_gr26_boundary_85
      *> rules: [GR-13.18.34.4-2, GR-13.18.34.4-3, GR-14.9.51.4-26]
      *> accept: [85, 2002]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> NOT PORTABLE AT 2002: GR22 a) and b) of §2002:14.8.47.3 do not
      *> agree on a WRITE that ends on the last line of the page body,
      *> which F3 and P3 do; the answer is the choice of WiseOwl COBOL.
      *> At 85 the text decides it: only a line that does not fit is an
      *> overflow, and the footing area reaches to the last line
      *> (§1985:VII.4.7.4 GR18).
      *> ISO §2023:14.9.51.4 GR26 a)/b) AT THE BOUNDARY — THE COBOL-85 TWIN
      *> of conformance-suite/cases/13.18.34-LINAGE/pb686_linage_gr26_boundary.cob.
      *>
      *> ⚖ THE DETERMINATION IS EDITION-INDEPENDENT, AND THIS FIXTURE
      *> IS WHAT MAKES THAT A MEASUREMENT RATHER THAN AN ASSERTION.
      *> docs/CONFORMANCE.md §4, "DETERMINATION — the §2023:14.9.51.4 GR26
      *> a)/b) boundary at LINAGE-COUNTER = page size" (kb/Work PB686)
      *> resolves a contradiction between GR26's printed arms and
      *> §2023:13.18.34.4 GR1/GR2/GR3/GR7. The 2023 twin carries the full
      *> derivation with its cite.py --check lines; it is not repeated
      *> here, because one rule belongs in one place. What is asserted
      *> HERE is that the boundary answers identically at --std 85.
      *>
      *> WHY IT SHOULD. docs/VERSION_CHANGE_REFERENCE.md records every
      *> edition delta on this material, and there is NO entry for
      *> GR26 a)/b), for the footing area of §2023:13.18.34.4 GR3, or for
      *> the LINAGE-COUNTER rules of GR7. The one WRITE/END-OF-PAGE
      *> delta it does record is Table 1 item 37 (2014→2023): what
      *> happens when an end-of-page condition occurs and NO
      *> END-OF-PAGE phrase is specified. Every WRITE below specifies
      *> BOTH the AT and the NOT AT phrase, so item 37 cannot reach
      *> this fixture and the two goldens are comparable line for
      *> line. The inventory rows GR-13.18.34.4-2, GR-13.18.34.4-3 and
      *> GR-14.9.51.4-26 all carry editions 85,2002,2014,2023; this
      *> fixture is the evidence for the 85 end of that claim.
      *>
      *> The PLN file repeats the FTG boundary through the PLAIN-WRITE
      *> entry point (§2023:13.18.34.4 GR7c 3 — an omitted ADVANCING
      *> phrase increments the counter by one), because the boundary
      *> comparison is reachable from more than one WRITE entry point
      *> and a one-arm fix is this repo's most reproducible defect.
      *>
      *> EXPECTED VALUES. Byte-identical to the 2023 twin's .out apart
      *> from nothing at all — the same seventeen lines, derived from
      *> §2023:13.18.34.4 GR7d (1 at OPEN OUTPUT), GR7 c) 2 (+1 per
      *> ADVANCING 1 LINE), GR7 c) 4 (reset to 1 on the overflow
      *> reposition), §2023:13.18.34.4 GR3 (the footing area includes the
      *> page-size line), §2023:13.18.34.4 GR1 (no FOOTING phrase ⇒ no
      *> end-of-page condition independent of page overflow) and
      *> §2023:14.9.51.4 GR26 as the determination reads it (arm a) at
      *> counter > page size, arm b) over [footing start, page size]).
      *> The two ⚖ lines are F3 (EOP with LC=  4, not LC=  1) and N3
      *> (NO-EOP with LC=  4): under the rejected literal reading of
      *> GR26 a) both would read EOP with LC=  1, and the last line of
      *> every page body would be unwritable.
      *> THE 2002 OUTPUT. Every WRITE names both phrases.
      *> §2002:14.8.47.3 GR23b: "The NOT END-OF-PAGE phrase, if
      *> specified, is ignored." so at 2002 an end-of-page condition
      *> runs only the END-OF-PAGE statements, which is the line each
      *> EOP row of the expected output holds; the LINAGE values are
      *> literals greater than zero. The 2002 expected output is
      *> therefore the 1985 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB686EOPB85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FTG ASSIGN TO "pb686b85-f.prt".
           SELECT NFT ASSIGN TO "pb686b85-n.prt".
           SELECT PLN ASSIGN TO "pb686b85-p.prt".
       DATA DIVISION.
       FILE SECTION.
       FD FTG LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 F-REC PIC X(4).
       FD NFT LINAGE IS 4 LINES.
       01 N-REC PIC X(4).
       FD PLN LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LF PIC 9(3).
       01 LN PIC 9(3).
       01 LP PIC 9(3).
       01  LF-E PIC ZZ9.
       01  LN-E PIC ZZ9.
       01  LP-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FTG.
           OPEN OUTPUT NFT.
           OPEN OUTPUT PLN.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LF TO LF-E
           MOVE LN TO LN-E
           DISPLAY "OPEN F=" LF-E " N=" LN-E.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F1 EOP"
               NOT AT END-OF-PAGE DISPLAY "F1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F1 LC=" LF-E.
           MOVE "BBBB" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F2 EOP"
               NOT AT END-OF-PAGE DISPLAY "F2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F2 LC=" LF-E.
           MOVE "CCCC" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F3 EOP"
               NOT AT END-OF-PAGE DISPLAY "F3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F3 LC=" LF-E.
           MOVE "DDDD" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F4 EOP"
               NOT AT END-OF-PAGE DISPLAY "F4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F4 LC=" LF-E.
           MOVE "EEEE" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N1 EOP"
               NOT AT END-OF-PAGE DISPLAY "N1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N1 LC=" LN-E.
           MOVE "FFFF" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N2 EOP"
               NOT AT END-OF-PAGE DISPLAY "N2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N2 LC=" LN-E.
           MOVE "GGGG" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N3 EOP"
               NOT AT END-OF-PAGE DISPLAY "N3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N3 LC=" LN-E.
           MOVE "HHHH" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N4 EOP"
               NOT AT END-OF-PAGE DISPLAY "N4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N4 LC=" LN-E.
           MOVE "IIII" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P1 EOP"
               NOT AT END-OF-PAGE DISPLAY "P1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P1 LC=" LP-E.
           MOVE "JJJJ" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P2 EOP"
               NOT AT END-OF-PAGE DISPLAY "P2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P2 LC=" LP-E.
           MOVE "KKKK" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P3 EOP"
               NOT AT END-OF-PAGE DISPLAY "P3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P3 LC=" LP-E.
           MOVE "LLLL" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P4 EOP"
               NOT AT END-OF-PAGE DISPLAY "P4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P4 LC=" LP-E.
           CLOSE FTG.
           CLOSE NFT.
           CLOSE PLN.
           STOP RUN.
