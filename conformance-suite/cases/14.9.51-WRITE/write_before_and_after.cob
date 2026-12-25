*>--- conformance-case
*> id: write_before_and_after
*> rules: [SR-14.9.51.3-17, DOC-A.3-37, FMT-14.9.51.2, GR-14.9.51.4-25]
*> accept: {from: 2023}
*> requires: [A.3-37, A.4.11]
*> source-format: free
*>---
      *> ISO §2023:14.9.51.2 Format 1 — WRITE … BEFORE AFTER ADVANCING … (COBOL-2023, Annex §2023:E.3.3 item 2).
      *> ⛔ THE PRINTED FORMAT WAS MEASURED OFF THE PDF (page 815, printed folio 785): the choice indicators
      *> — the | bars, enclosed by braces — enclose ONLY the two WORDS BEFORE and AFTER; ADVANCING and the
      *> whole operand group sit OUTSIDE them, ONCE. §2023:5.2.6.4: "one or more of the alternatives contained
      *> within the choice indicators shall be specified, but any single alternative shall be specified only
      *> once. … The alternatives may be specified in any order." So the spellings are BEFORE …, AFTER …,
      *> BEFORE AFTER … and AFTER BEFORE … — never two ADVANCING operands (kb/Work PB712; the two-operand
      *> spelling this golden used to carry is now the negative fixture pb712-write-two-advancing-operands).
      *>
      *> EXPECTED VALUES, DERIVED BEFORE THEY WERE MEASURED:
      *>  • §2023:14.9.51.4 GR25a advances the page "the number of lines equal to that value" — ONE advance, of
      *>    the ONE printed operand, however many of the two words precede it. §2023:13.18.34.4 GR7c then increments
      *>    LINAGE-COUNTER by that amount and GR7 d) sets it to 1 at OPEN OUTPUT. So on a 20-line body:
      *>    OPEN 001; BEFORE AFTER ADVANCING 3 -> 004; AFTER BEFORE ADVANCING 2 -> 006; and the CONTROL
      *>    write, a lone BEFORE ADVANCING 3, -> 009. A two-advance reading would read 007 / 011 / 014.
      *>  • §2023:14.9.51.4 GR25 e)/f) place that one advance: e) presents the line BEFORE the page is advanced;
      *>    f) second sentence — "If the AFTER phrase is used and the BEFORE phrase is also used, the printed
      *>    page is advanced … after the line was presented as specified in General rule 25e" — puts the PAIR
      *>    on e)'s side. So the pair presents FIRST, exactly as a lone BEFORE does, and a lone AFTER does not.
      *>    The medium's line layout is the implementor's, so it is not read back.
      *>  • §2023:14.9.51.4 GR26a + §2023:13.18.34.4 GR7c 4: on a 4-line body from counter 1, the pair's advance of 4
      *>    leaves the counter past the page body, so the end-of-page condition occurs (GR27 b) transfers to
      *>    the AT END-OF-PAGE imperative) and the device is repositioned — EOP, then LINAGE-COUNTER 001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB712WBA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "wba-conf.prt".
           SELECT EOPF ASSIGN TO "wba-eop.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF LINAGE IS 20 LINES.
       01 P-REC PIC X(6).
       FD EOPF LINAGE IS 4 LINES.
       01 E-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 LC PIC 9(3).
01  LC-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
      *>   ── ONE advance for the pair, and the two word orders (§2023:5.2.6.4 "in any order") ──
           OPEN OUTPUT PRTF.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           MOVE LC TO LC-E
           DISPLAY "OPEN LC=" LC-E.
           MOVE "AAA" TO P-REC.
           WRITE P-REC BEFORE AFTER ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           MOVE LC TO LC-E
           DISPLAY "PAIR LC=" LC-E.
           MOVE "BBB" TO P-REC.
           WRITE P-REC AFTER BEFORE ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           MOVE LC TO LC-E
           DISPLAY "REVERSED LC=" LC-E.
           MOVE "CCC" TO P-REC.
           WRITE P-REC BEFORE ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER OF PRTF TO LC.
           MOVE LC TO LC-E
           DISPLAY "BEFORE-ONLY LC=" LC-E.
           CLOSE PRTF.
      *>   ── GR26 a) / GR27 b): the pair's one advance can raise end-of-page ──
           OPEN OUTPUT EOPF.
           MOVE "EEE" TO E-REC.
           WRITE E-REC BEFORE AFTER ADVANCING 4 LINES
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF EOPF TO LC.
           MOVE LC TO LC-E
           DISPLAY "EOP LC=" LC-E.
           CLOSE EOPF.
           STOP RUN.
