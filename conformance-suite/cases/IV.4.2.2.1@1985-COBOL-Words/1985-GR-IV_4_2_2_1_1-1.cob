      *>--- conformance-case
      *> id: 1985-GR-IV_4_2_2_1_1-1
      *> rules: [1985-GR-IV.4.2.2.1.1-1, 1985-GR-IV.4.2.2.1.1-11, 1985-GR-IV.4.2.2.1.1-12, 1985-GR-IV.4.2.2.1.1-13, 1985-GR-IV.4.2.2.1.1-16, 1985-GR-IV.4.2.2.1.1-17, 1985-GR-IV.4.2.2.1.1-18, 1985-GR-IV.4.2.2.1.1-3, 1985-GR-IV.4.2.2.1.1-4, 1985-GR-IV.4.2.2.1.1-5, 1985-GR-IV.4.2.2.1.1-6, 1985-GR-IV.4.2.2.1.1-7, 1985-GR-IV.4.2.2.1.1-8]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:IV.4.2.2.1.1 GR1; §1985:IV.4.2.2.1.1 GR11; §1985:IV.4.2.2.1.1 GR12;
      *> §1985:IV.4.2.2.1.1 GR13; §1985:IV.4.2.2.1.1 GR16;
      *> §1985:IV.4.2.2.1.1 GR17; §1985:IV.4.2.2.1.1 GR18;
      *> §1985:IV.4.2.2.1.1 GR3; §1985:IV.4.2.2.1.1 GR4;
      *> §1985:IV.4.2.2.1.1 GR5; §1985:IV.4.2.2.1.1 GR6;
      *> §1985:IV.4.2.2.1.1 GR7; §1985:IV.4.2.2.1.1 GR8 (COBOL Words).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-02 probe: 1985-GR-IV.4.2.2.1.1-1..19 each type of user-
      * defined word, spelled with digits and hyphens as permitted by
      * §1985:IV.4.2.2.1.1 p1, is accepted where its format needs it.
      * The mnemonic-name of GR10 is not among them: a mnemonic-name
      * names an implementor-name (§1985:C.2 item 12), which no
      * portable test writes.
      * kb/Work PB6844: the symbolic-character SYM-3 is observed by moving it to a
      * data item and comparing it with itself (the form a DISPLAYed symbolic
      * character takes is the implementor's, §1985:VI.4.5.4 GR8).
      * TAB-9 is set to spaces first: a data item with no VALUE clause holds no defined
      * initial value (a second compiler starts it at NUL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDW-TYPES-1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-2 IS NATIVE
           SYMBOLIC CHARACTERS SYM-3 IS 66
           CLASS CLS-4 IS "A" THRU "C".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-5 ASSIGN TO "UDWT5.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-5.
       01  REC-6                PIC X(4).
       WORKING-STORAGE SECTION.
       01  HOLD-1               PIC X.
       01  DATA-7               PIC X(4) VALUE "ACCA".
           88  COND-8           VALUE "ACCA".
       01  TAB-9.
           05  ELEM-10 PIC X OCCURS 3 TIMES INDEXED BY IDX-11.
       PROCEDURE DIVISION.
       SEC-12 SECTION.
       PARA-13.
           IF COND-8 DISPLAY "COND-8".
           IF DATA-7 IS CLS-4 DISPLAY "CLS-4".
           MOVE SYM-3 TO HOLD-1.
           IF HOLD-1 = SYM-3 DISPLAY "SYM-3".
           MOVE SPACES TO TAB-9.
           SET IDX-11 TO 2.
           MOVE "X" TO ELEM-10 (IDX-11).
           DISPLAY TAB-9.
           PERFORM 0014 OF 0015.
           STOP RUN.
       0015 SECTION 60.
       0014.
           DISPLAY "SEG-60".
