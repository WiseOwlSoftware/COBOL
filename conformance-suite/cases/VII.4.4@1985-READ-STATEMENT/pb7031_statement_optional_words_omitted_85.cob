      *>--- conformance-case
      *> id: pb7031_statement_optional_words_omitted_85
      *> rules: [1985-FMT-VII.4.2.2, 1985-FMT-VII.4.3.2,
      *>     1985-FMT-VII.4.4.2, 1985-FMT-VII.4.6.2,
      *>     1985-FMT-VII.4.7.2, 2014-FMT-14.9.47.1, 2014-FMT-14.9.29.1,
      *>    2014-FMT-14.9.26.1]
      *> accept: [85, 2014]
      *> requires: [2014-A.3-27, 2014-A.3-31, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.2.2 to VII.4.7.2 (THE CLOSE, OPEN, READ, USE AND
      *> WRITE STATEMENTS), optional words left out as the formats
      *> allow: WITH in OPEN ... WITH NO REWIND and CLOSE ... WITH LOCK,
      *> AT in the AT END and NOT AT END phrases of READ, ON in USE
      *> AFTER STANDARD EXCEPTION PROCEDURE ON, ADVANCING, LINE and
      *> LINES in WRITE ... ADVANCING, and AT in AT END-OF-PAGE. The
      *> meaning is that of the full forms. FA is a single reel/unit
      *> file, which §1985:VII.4.3.4 GR9a requires of NO REWIND, and
      *> GR10 has the phrase ignored where it does not apply to the
      *> medium.
      *>   FA holds ONE1. OPEN INPUT FA NO REWIND opens it at its
      *>   beginning: the first READ gets ONE1 (NOT END runs), the
      *>   second is at end (END runs and the USE procedure of
      *>   §1985:VII.4.4.4 GR10b does not).
      *>   FF has LINAGE 5 FOOTING 4. After OPEN OUTPUT the counter is 1
      *>   (§1985:VII.3.7.4 GR9d); WRITE AFTER 3 adds 3: counter 4, the
      *>   footing line, so the end-of-page imperative runs
      *>   (§1985:VII.4.7.4 GR18): EOP 1. WRITE AFTER 1 adds 1: counter
      *>   5, within the footing area: EOP 2. WRITE AFTER ADVANCING 1
      *>   would make it 6, past the body of 5: a page overflow, the
      *>   record goes to line 1 of the next page and the end-of-page
      *>   imperative runs after it (§1985:VII.4.7.4 GR18): EOP 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN "pb7031sa.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FA-ST.
           SELECT FF ASSIGN "pb7031sf.prt" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(4).
       FD  FF LINAGE 5 FOOTING 4.
       01  FF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FA-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE FA.
       FA-ERR-1.
           DISPLAY "USE FA " FA-ST.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT FA NO REWIND.
           MOVE "ONE1" TO FA-REC.
           WRITE FA-REC.
           CLOSE FA.
           OPEN INPUT FA NO REWIND.
           READ FA END DISPLAY "EARLY END"
               NOT END DISPLAY "GOT " FA-REC.
           READ FA END DISPLAY "AT END"
               NOT END DISPLAY "GOT " FA-REC.
           CLOSE FA LOCK.
           OPEN OUTPUT FF.
           MOVE "LIN1" TO FF-REC.
           WRITE FF-REC AFTER 3
               END-OF-PAGE DISPLAY "EOP 1".
           MOVE "LIN2" TO FF-REC.
           WRITE FF-REC AFTER 1
               END-OF-PAGE DISPLAY "EOP 2".
           MOVE "LIN3" TO FF-REC.
           WRITE FF-REC AFTER ADVANCING 1
               END-OF-PAGE DISPLAY "EOP 3".
           CLOSE FF.
           STOP RUN.
