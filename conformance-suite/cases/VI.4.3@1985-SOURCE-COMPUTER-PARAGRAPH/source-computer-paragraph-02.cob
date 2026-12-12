      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5990-misplaced-debugging-line-reported-once
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph." The DATE-WRITTEN paragraph below is written on a
      *> debugging line before it; §1985:VI.4.3.4 GR4 compiles debugging
      *> lines as that presentation specifies. The unit has no mode, and
      *> the one cause is reported once, as COBOL7060 alone (kb/Work
      *> PB5990, PB5212).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5990E.
      DDATE-WRITTEN. TODAY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5990-valid-debugging-line-not-blamed-for-a-plain-line-error
      *> rules: [1985-GR-VI.4.3.4-4]
      *> portable: unverified
      *>---
      *> §1985:VI.7.3: the D line below is valid source. The plain line
      *> after it has literals with no separator (COBOL2633, §1985:IV.4.2.1
      *> SR5); that error is the plain line's own, so only COBOL2633 is
      *> reported and the valid debugging line is not blamed with COBOL7061
      *> (kb/Work PB5990).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5990G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "OK".
           DISPLAY "A""B"'C'.
           STOP RUN.
      *>--- test
      *> id: pb5466-debugging-line-no-mode-parses-both-ways
      *> rules: [1985-GR-VI.4.3.4-4, 1985-SR-VI.7.3-p5]
      *> accept: [85]
      *>---
      *> §1985:VI.7.3: "The content of a debugging line must be such
      *> that a syntactically correct program is formed with or without
      *> the debugging lines being considered as comment lines." The
      *> control of pb5466-debugging-line-syntax-no-mode: the unit has
      *> no WITH DEBUGGING MODE, so the debugging lines are comment
      *> lines, and each is a complete statement, so the program formed
      *> with them as source is syntactically correct too and compiles.
      *> Derivation: the debugging lines do not run (§1985:VI.4.3.4
      *> GR5, comment lines without the mode), so only "END" prints.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5466C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       PROCEDURE DIVISION.
       P1.
      D    DISPLAY "DEBUG ONE".
           DISPLAY "END".
      D    DISPLAY
      D        "DEBUG TWO".
           EXIT PROGRAM.
       END PROGRAM PB5466C.
      *>--- test
      *> id: 1985-GR-VI_4_3_4-5
      *> rules: [1985-GR-VI.4.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.4.3.4 GR5 (THE SOURCE-COMPUTER PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DBGTST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER.
000600 PROCEDURE DIVISION.
000700 P1.
000800     DISPLAY "BEFORE".
000900D    DISPLAY "DEBUG".
001000     DISPLAY "AFTER".
001100     EXIT PROGRAM.
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5588-floating-on-source-debugging-line-85
      *> rules: [1985-GR-VI.4.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5588. §1985:VI.4.3.4 GR5 compiles a debugging line
      *>   as a comment line only "[i]f the WITH DEBUGGING MODE clause
      *>   is not specified". This program specifies it, so the
      *>   debugging line in MAIN-PARA is program text, COBOL-85 has no
      *>   floating comment indicator, and the characters that
      *>   COBOL-2002 made one are refused (COBOL0900). The control is
      *>   pb5588_floating_text_in_debugging_comment_85, the same line
      *>   with no mode. Fails if the comment treatment of a debugging
      *>   line is read without asking the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5588SD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN".
      D    MOVE 2 TO W *> a 2002 floating comment
           STOP RUN.
      *>--- test
      *> id: pb5214-debugging-line-copy-mode
      *> rules: [1985-GR-VI.4.3.4-5, 1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [PB5214-DL1.cpy, PB5214-DL2.cpy, PB5214-DL3.cpy, PB5214-DL4.cpy]
      *>---
      *> §1985:XII.2.4 GR9: each text word introduced by a COPY statement
      *> that begins on a debugging line appears on a debugging line.
      *> §1985:VI.4.3.4 GR4: with WITH DEBUGGING MODE the debugging lines
      *> are compiled, so the copied text of a debugging-line COPY runs
      *> (REPLACING, and the text after the statement's
      *> period included), and so does a debugging line of a library.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5214B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    COPY PB5214-DL1.
      D    COPY PB5214-DL2.
      D    COPY PB5214-DL3 REPLACING ==TEXT-WORD== BY ==ITEM-A==.
           COPY PB5214-DL4.
      D    COPY PB5214-DL1. DISPLAY "TAIL-ON-D-LINE".
           DISPLAY ITEM-A.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM PB5214B.
      *>--- test
      *> id: pb5214-debugging-line-copy-no-mode
      *> rules: [1985-GR-VI.4.3.4-5, 1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [PB5214-DL1.cpy, PB5214-DL2.cpy, PB5214-DL3.cpy, PB5214-DL4.cpy]
      *>---
      *> §1985:XII.2.4 GR9: each text word introduced by a COPY statement
      *> that begins on a debugging line appears on a debugging line.
      *> §1985:VI.4.3.4 GR5: without WITH DEBUGGING MODE any debugging
      *> lines are compiled as if they were comment lines, so the copied
      *> text of a debugging-line COPY (REPLACING, and the
      *> text after the statement's period included) is comment; the
      *> normal COPY of a library holding its own debugging line keeps
      *> its normal line and drops its debugging line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5214A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1.
       OBJECT-COMPUTER. COMPUTER-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A PIC X(4) VALUE "INIT".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    COPY PB5214-DL1.
      D    COPY PB5214-DL2.
      D    COPY PB5214-DL3 REPLACING ==TEXT-WORD== BY ==ITEM-A==.
           COPY PB5214-DL4.
      D    COPY PB5214-DL1. DISPLAY "TAIL-ON-D-LINE".
           DISPLAY ITEM-A.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM PB5214A.
      *>--- test
      *> id: 1985-SR-VI_4_3_3-1
      *> rules: [1985-SR-VI.4.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.4.3.3 SR1 (THE SOURCE-COMPUTER PARAGRAPH). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL7654 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. "XYZ".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb6714-enter-as-computer-name-85
      *> rules: [1985-SR-VI.4.3.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - ENTER is a reserved word (§1985:III.2), so it is no computer-name (§1985:VI.4.3.3 SR1:
      *> "Computer-name is a system-name."). The refusal names the word at the computer-name slot (COBOL7654),
      *> not a stray COBOL0001 at the period after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714EN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ENTER.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
      *>--- test
      *> id: pb6714-length-as-computer-name-85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-IV.4.2.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - §1985:IV.4.2.2.1 SR2b: "The COBOL words LENGTH, RANDOM, and SUM may not be used as a
      *> system-name or as a user-defined word regardless of context". A computer-name is a system-name
      *> (§1985:VI.4.3.3 SR1), so SOURCE-COMPUTER. LENGTH. is refused (COBOL7654) citing SR2b, not the
      *> general reserved-word rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714LN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. LENGTH.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
      *>--- test
      *> id: pb5795-computer-name-is-implementor-name-85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-VI.4.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5795. "Computer-name is a system-name."
      *> (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), and of the three
      *> types of system-names, computer-name, implementor-name and
      *> language-name, §1985:IV.4.2.2.1.2 says: "Within a given
      *> implementation these three types of system-names form disjoint
      *> sets; a given system-name may belong to one and only one of
      *> them." CONSOLE is this implementation's device-name and EBCDIC
      *> its ALPHABET code-name (DOC-A.1-198, items 183 and 189), both
      *> implementor-names, so neither is a computer-name at 85 and each
      *> paragraph is refused with COBOL7624 at its name; SPECIAL-NAMES
      *> uses CONSOLE as the implementor-name it is. From 2002 the same
      *> words are computer-names
      *> (pb5795_computer_name_spelled_as_device_name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5795R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. CONSOLE.
       OBJECT-COMPUTER. EBCDIC.
       SPECIAL-NAMES. CONSOLE IS MYCON.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN" UPON MYCON.
           STOP RUN.
      *>--- test
      *> id: pb5884-computer-name-is-assign-or-delimiter-name-85
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-VI.4.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5884. "Computer-name is a system-name."
      *> (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), and of the three
      *> types of system-names, computer-name, implementor-name and
      *> language-name, §1985:IV.4.2.2.1.2 says: "Within a given
      *> implementation these three types of system-names form disjoint
      *> sets; a given system-name may belong to one and only one of
      *> them." DISK is this implementation's ASSIGN device class
      *> (DOC-A.1-71) and LINE-SEQUENTIAL its RECORD DELIMITER name
      *> (DOC-A.1-150), both implementor-names, so neither is a
      *> computer-name at 85 and each paragraph is refused with
      *> COBOL7624 at its name; the file control entry uses both as the
      *> implementor-names they are. From 2002 the same words are
      *> computer-names (pb5884_computer_name_spelled_as_assign_name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5884R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. DISK.
       OBJECT-COMPUTER. LINE-SEQUENTIAL.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO DISK "pb5884r.dat"
               RECORD DELIMITER IS LINE-SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           STOP RUN.
