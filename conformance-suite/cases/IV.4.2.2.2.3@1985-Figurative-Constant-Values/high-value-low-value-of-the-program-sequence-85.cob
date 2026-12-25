      *>--- conformance-case
      *> id: high-value-low-value-of-the-program-sequence-85
      *> rules: [1985-GR-IV.4.2.2.2.3-3, 1985-GR-IV.4.2.2.2.3-4,
      *>    1985-GR-VI.4.4.4-2, 1985-GR-XVI.2.2.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3 GR3: HIGH-VALUE "Except in the
      *> SPECIAL-NAMES paragraph, represents one or more of the
      *> character that has the highest ordinal position in the program
      *> collating sequence", and GR4 says the same of LOW-VALUE and
      *> the lowest. In the SPECIAL-NAMES paragraph they are the
      *> characters with "the highest and lowest positions,
      *> respectively, in the native collating sequence"
      *> (§1985:VI.4.5.4 GR7).
      *> FIGSEQ has no PROGRAM COLLATING SEQUENCE clause, so its own
      *> HIGH-VALUE and LOW-VALUE, NH and NL, are the native ones.
      *> FIGSEQR reverses the native sequence: HIGH-VALUE THRU
      *> LOW-VALUE gives the native highest character the first
      *> position and the native lowest the last. Its HIGH-VALUE is
      *> therefore NL and its LOW-VALUE is NH.
      *> It fails where a figurative constant is a fixed character of
      *> the native set, or where one written in the SPECIAL-NAMES
      *> paragraph is not the native one: then FIGSEQR has another
      *> first or last character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGSEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NH PIC X.
       01  NL PIC X.
       01  RHV PIC X.
       01  RLV PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE HIGH-VALUE TO NH.
           MOVE LOW-VALUE TO NL.
           MOVE SPACE TO RHV.
           MOVE SPACE TO RLV.
           CALL "FIGSEQR" USING RHV RLV.
           IF RHV = NL
               DISPLAY "HIGH-VALUE IS THE NATIVE LOWEST"
           ELSE
               DISPLAY "HIGH-VALUE IS ANOTHER CHARACTER".
           IF RLV = NH
               DISPLAY "LOW-VALUE IS THE NATIVE HIGHEST"
           ELSE
               DISPLAY "LOW-VALUE IS ANOTHER CHARACTER".
           STOP RUN.
       END PROGRAM FIGSEQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGSEQR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS SEQ-1.
       SPECIAL-NAMES.
           ALPHABET SEQ-1 IS HIGH-VALUE THRU LOW-VALUE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  H1 PIC X.
       01  L1 PIC X.
       PROCEDURE DIVISION USING H1 L1.
       SUB-PARA.
           MOVE HIGH-VALUE TO H1.
           MOVE LOW-VALUE TO L1.
           EXIT PROGRAM.
       END PROGRAM FIGSEQR.
