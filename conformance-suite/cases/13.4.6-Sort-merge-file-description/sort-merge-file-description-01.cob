      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb829-sd-unrecognized-clause
      *> rules: [FMT-13.4.6.2]
      *> portable: unverified
      *>---
      *> kb/Work PB829 - the CLOSED ISO 13.4.6.2 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1970.
      *> The 13.4.6.2 clause list was RENDERED from the printed page (PDF p376 / folio 346) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb829sd.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SF WIBBLE WOBBLE.
       01 SREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb1291_sd_record_from_into_85
      *> rules: [SR-13.4.6.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB1291 - ISO 13.4.6.3 SR4: "A record description entry associated with file-name-1 shall not
      *> be specified in an input-output statement other than following the word FROM or the word INTO."
      *> cite.py: OK 13.4.6.3 4). THE PERMITTED ARM: an SD record after INTO (READ) and after FROM (WRITE)
      *> binds and runs. The forbidden arm is the negative pb1291-sd-record-advancing. Expected values follow
      *> from the SORT (records are returned in ascending key order) and the implicit MOVEs of the FROM and
      *> INTO phrases.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB1291POS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT1 ASSIGN TO "w1031gpb1291.dat".
           SELECT SRT ASSIGN TO "w1031gpb1291s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD OUT1.
       01 OUT-REC PIC X(4).
       SD SRT.
       01 SRT-REC.
          05 SRT-K PIC X(2).
          05 SRT-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(4).
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA SECTION.
       M-1.
           SORT SRT ON ASCENDING KEY SRT-K
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           OPEN INPUT OUT1.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT1 INTO SRT-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "READ INTO " SRT-REC
               END-READ
           END-PERFORM.
           CLOSE OUT1.
           EXIT PROGRAM.
       IN-PROC SECTION.
       I-1.
           MOVE "BBxx" TO SRT-REC.
           RELEASE SRT-REC.
           MOVE "AAyy" TO SRT-REC.
           RELEASE SRT-REC.
       OUT-PROC SECTION.
       O-1.
           OPEN OUTPUT OUT1.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SRT INTO WS-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "RETURNED " WS-REC
                       WRITE OUT-REC FROM SRT-REC
               END-RETURN
           END-PERFORM.
           CLOSE OUT1.
       END PROGRAM W1031GPB1291POS.
