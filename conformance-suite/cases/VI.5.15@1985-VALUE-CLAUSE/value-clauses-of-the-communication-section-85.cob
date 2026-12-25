      *>--- conformance-case
      *> id: value-clauses-of-the-communication-section-85
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of cond-name-without-value-in-cd-85.
      *> §1985:VI.5.15.6 GR1c: "VALUE clauses in the Working-Storage and
      *> Communication Sections of a program take effect only when the
      *> program is placed into its initial state. If the VALUE clause
      *> is used in the description of the data item, the data item is
      *> initialized to the defined value."
      *> VCDSUB shows two items of its CD record and changes them. The
      *> first call finds the defined values, the second the changed
      *> ones; after the CANCEL the program is in its initial state
      *> again and the third call finds the defined values.
      *> Fails if the VALUE clauses of the CD record have no effect
      *> (other characters on the first call), or take effect on each
      *> call (Z on the second).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VCDMAIN.
       PROCEDURE DIVISION.
       P1.
           CALL "VCDSUB".
           CALL "VCDSUB".
           CANCEL "VCDSUB".
           CALL "VCDSUB".
           STOP RUN.
       END PROGRAM VCDMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VCDSUB.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CDREC.
           05  FILLER PIC X(10).
           05  MARK PIC X VALUE "Z".
               88  M-Z VALUE "Z".
           05  DEST PIC X(12) VALUE "QUEUE-ONE".
       PROCEDURE DIVISION.
       P1.
           IF M-Z DISPLAY "Z ON  [" DEST "]"
               ELSE DISPLAY "Z OFF [" DEST "]".
           MOVE "Y" TO MARK.
           MOVE "OTHER" TO DEST.
           EXIT PROGRAM.
       END PROGRAM VCDSUB.
