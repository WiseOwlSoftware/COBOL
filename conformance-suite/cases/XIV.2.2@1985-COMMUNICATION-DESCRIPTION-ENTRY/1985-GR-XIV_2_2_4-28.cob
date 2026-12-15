      *>--- conformance-case
      *> id: 1985-GR-XIV_2_2_4-28
      *> rules: [1985-GR-XIV.2.2.4-28]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines hold only when the message control
      *>   system did not schedule the program, and "Whenever a program is
      *>   scheduled by the message control system (MCS) to process a message"
      *>   the CD items are set by it (§1985:XIV.2.2.4 GR6), which the
      *>   implementor decides.
      *> §1985:XIV.2.2.4 GR28 (THE COMMUNICATION DESCRIPTION ENTRY). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      * X3.23-1985 XIV 2.2.4 general rule 28: run without the MCS, the
      * INITIAL input-output CD's terminal name is spaces before the
      * first statement, whatever the record's VALUE clause holds;
      * the rest of the area keeps its initial value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IO-DATE-E PIC ZZZZZ9.
       01  IO-TIME-E PIC ZZZZZZZ9.
       COMMUNICATION SECTION.
       CD  IOCD FOR INITIAL I-O.
       01  IOCD-REC.
           02  IO-DATE PIC 9(6)  VALUE 123456.
           02  IO-TIME PIC 9(8)  VALUE 12345678.
           02  IO-TERM PIC X(12) VALUE "TERMINAL".
           02  FILLER  PIC X(7).
       PROCEDURE DIVISION.
       P1.
           IF IO-TERM = SPACES
               DISPLAY "TERMINAL SPACES"
           ELSE
               DISPLAY "TERMINAL NOT SPACES".
           MOVE IO-DATE TO IO-DATE-E
           MOVE IO-TIME TO IO-TIME-E
           DISPLAY "DATE " IO-DATE-E " TIME " IO-TIME-E.
           STOP RUN.
