      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XII_1_1-p1
      *> rules: [1985-GR-XII.1.1-p1, 1985-GR-XII.1.2-p1, 1985-GR-XII.1.2-p2]
      *> accept: [85]
      *> files: [S17PAR.cpy, S17TXT.cpy]
      *>---
      *> kb/Work PB6904: portable. The group of words that COPY REPLACING
      *> replaces is an alphanumeric PIC XX item holding "07" (it was a
      *> numeric PIC 99 item holding 7), because a numeric item's DISPLAY
      *> form is the implementor's (§1985:VI.6.10.4 GR1: "Any conversion of
      *> data required between literal-1 or the data item referenced by
      *> identifier-1 and the hardware device is defined by the
      *> implementor"). The pseudo-text match and the replacement are the
      *> same (§1985:XII.2.4 GR5: "The comparison operation to
      *> determine text replacement occurs in the following manner").
      *> §1985:XII.1.1 p1; §1985:XII.1.2 p1; §1985:XII.1.2 p2
      *> (INTRODUCTION TO THE SOURCE TEXT MANIPULATION MODULE). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-17.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * XII.1.1-p1, XII.1.2-p1, XII.1.2-p2: COPY with no REPLACING
      * copies unchanged; COPY REPLACING replaces a literal, an
      * identifier, a word and a group of words (pseudo-text); REPLACE
      * works alone and also on text a COPY brought in.
      * Expected: UNCHANGED LIT-01 PLAIN 07 / REPL NEW-01 NEWNM 09 /
      * COPIED XYZ / ALONE DONE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY S17TXT.
       COPY S17TXT REPLACING "LIT-01" BY "NEW-01"
                             OLDNAME BY NEWNAME
                             W-WORD BY W-OTHER
                             ==PIC XX VALUE "07"==
                                BY ==PIC XX VALUE "09"==
                             GRPA BY GRPB.
       01  FOO-TXT PIC X(3) VALUE "ABC".
       01  BAR-TXT PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "UNCHANGED " OLDNAME " " W-WORD " " GRPA.
           MOVE "NEWNM" TO W-OTHER.
           DISPLAY "REPL " NEWNAME " " W-OTHER " " GRPB.
           REPLACE ==FOO-TXT== BY ==BAR-TXT==
                   ==ALONE-WORD== BY =="ALONE DONE"==.
           COPY S17PAR.
           DISPLAY ALONE-WORD.
           EXIT PROGRAM.
       END PROGRAM CR85.
