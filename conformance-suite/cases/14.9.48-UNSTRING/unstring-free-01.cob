*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1183-unstring-into-repeated
*> rules: [FMT-14.9.48.2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.48.2 general format — ONE INTO, then the repeated receiver group (kb/Work PB1183):
      *>   INTO { identifier-4 [ DELIMITER IN identifier-5 ] [ COUNT IN identifier-6 ] } …
      *>   cite.py --check 14.9.48.2 "INTO" -> OK §2023:14.9.48.2 (General format)
      *> The ellipsis follows the BRACED group, so it repeats the receivers and never the INTO keyword.
      *> `INTO A INTO B` is a spelling no edition prints; the grammar's old `unstringIntoPhrase+` compiled
      *> it at every --std and ran A=[AB  ] B=[CD5E]. The second INTO is a syntax error at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1183N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(12) VALUE "AB,CD5EF".
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED BY "," INTO A INTO B.
           DISPLAY "[" A "][" B "]".
           STOP RUN.
*>--- test
*> id: pb1184_unstring_zero_length_sender_terminates
*> rules: [GR-14.9.48.4-2, GR-14.9.48.4-15]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1184 - ISO 14.9.48.4 GR2: "If the data item referenced by
      *>   identifier-1 is a zero-length item, execution of the UNSTRING
      *>   statement terminates immediately."
      *> cite.py --check 14.9.48.4 "If the data item referenced by
      *>   identifier-1 is a zero-length item, execution of the UNSTRING
      *>   statement terminates immediately" -> OK  14.9.48.4 2)
      *> Derivation: GR2 ends the statement before any other rule, so no
      *>   overflow condition exists (GR15 a is never reached) and neither
      *>   the ON nor the NOT ON OVERFLOW imperative runs (GR17 acts after
      *>   a completed transfer, and none took place); A1, the pointer and
      *>   the tally are untouched. T1 and T2 print only their own line.
      *>   T3 is the control: a non-zero-length sender still takes the
      *>   NOT ON OVERFLOW arm (all of "A" is examined, one receiver).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1184.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X DYNAMIC LENGTH.
       01 A1 PIC X(4) VALUE "1111".
       01 P PIC 9 VALUE 1.
       01 T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           MOVE "" TO WS-D
           UNSTRING WS-D DELIMITED BY "," INTO A1
               ON OVERFLOW DISPLAY "T1 OVF"
               NOT ON OVERFLOW DISPLAY "T1 NOVF"
           END-UNSTRING
           DISPLAY "T1 " A1
           UNSTRING WS-D DELIMITED BY "," INTO A1
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "T2 OVF"
               NOT ON OVERFLOW DISPLAY "T2 NOVF"
           END-UNSTRING
           DISPLAY "T2 " A1 " " P " " T
           MOVE "A" TO WS-D
           UNSTRING WS-D DELIMITED BY "," INTO A1
               ON OVERFLOW DISPLAY "T3 OVF"
               NOT ON OVERFLOW DISPLAY "T3 NOVF"
           END-UNSTRING
           DISPLAY "T3 " A1
           GOBACK.
END PROGRAM PB1184.
*>--- test
*> id: pb1185-national-unstring-delimiter-at-85
*> rules: [GR-14.9.48.4-7]
*> portable: unverified
*>---
*> THE NEGATIVE BELOW THE INTRODUCING EDITION (kb/Work PB1185). ISO 14.9.48.4 GR7 makes a figurative
*> delimiter a NATIONAL literal when identifier-1 is national, and 8.3.3.6.4 GR6 then takes its
*> HIGH-VALUE / LOW-VALUE from the national program collating sequence -
*> conformance:cases/14.9.48-UNSTRING/pb1185_figurative_delimiter_national_pcs is the positive. National data and the
*> PROGRAM COLLATING SEQUENCE ... FOR NATIONAL phrase are COBOL-2002 introductions, so the same statement
*> over a national sender is not conforming COBOL-85 and the edition gate refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1185N85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-SRC PIC N(5) VALUE N"ABCDE".
       01 N-1   PIC N(5).
       01 N-2   PIC N(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING N-SRC DELIMITED BY LOW-VALUE INTO N-1 N-2.
           DISPLAY N-1 N-2.
           STOP RUN.
*>--- test
*> id: pb1185_figurative_delimiter_national_pcs
*> rules: [GR-14.9.48.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1185 - a figurative constant in a STRING / UNSTRING operand
      *> position takes the program collating sequence of the characters its
      *> CONTEXT requires (ISO 8.3.3.6.4 GR6: "If the context of the figurative
      *> constant requires national characters, the national program collating
      *> sequence is used; otherwise, the alphanumeric program collating sequence
      *> is used"). UNSTRING 14.9.48.4 GR7 makes a figurative delimiter a national
      *> literal when identifier-1 is national; STRING 14.9.43.4 GR2 gives a
      *> figurative literal-1 / literal-2 the usage of identifier-3.
      *> The two sequences here have DIFFERENT extremes: alphanumeric STD-SEQ
      *> (literal alphabet "ZY") has LOW-VALUE "Z" (12.3.7 GR9 - position 0),
      *> national REV-NAT (N"CBA") has LOW-VALUE "C" and HIGH-VALUE the largest
      *> unspecified code unit. Before the fix every figurative in these
      *> positions took the ALPHANUMERIC sequence, so a national sender split at
      *> "Z" (or never matched) instead of at "C".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1185FDN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS STD-SEQ
               FOR NATIONAL IS REV-NAT.
       SPECIAL-NAMES.
           ALPHABET STD-SEQ IS "ZY"
           ALPHABET REV-NAT FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-SRC PIC N(5) VALUE N"AZCBD".
       01 N-1   PIC N(5).
       01 N-2   PIC N(5).
       01 N-H   PIC N(5).
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(5).
       01 X-SRC PIC X(5) VALUE "AZCBD".
       01 X-1   PIC X(5).
       01 X-2   PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
      *> UNSTRING, national sender: LOW-VALUE is the national "C".
           UNSTRING N-SRC DELIMITED BY LOW-VALUE INTO N-1 N-2.
           DISPLAY "UN-LOW=[" N-1 "][" N-2 "]".
      *> UNSTRING, national sender: HIGH-VALUE is the national sequence's,
      *> the same character MOVE HIGH-VALUE stores into a national item.
           MOVE N"AB" TO N-H(1:2).
           MOVE HIGH-VALUE TO N-H(3:1).
           MOVE N"CD" TO N-H(4:2).
           MOVE SPACES TO N-1 N-2.
           UNSTRING N-H DELIMITED BY HIGH-VALUE INTO N-1 N-2.
           DISPLAY "UN-HIGH=[" N-1 "][" N-2 "]".
      *> UNSTRING, alphanumeric sender: LOW-VALUE is the alphanumeric "Z".
           UNSTRING X-SRC DELIMITED BY LOW-VALUE INTO X-1 X-2.
           DISPLAY "UX-LOW=[" X-1 "][" X-2 "]".
      *> STRING into a national identifier-3: the delimiter is national.
           MOVE SPACES TO NG1.
           STRING N-SRC DELIMITED BY LOW-VALUE INTO NG.
           DISPLAY "SN-DELIM=[" NG1 "]".
      *> STRING into a national identifier-3: a figurative SENDER is a
      *> one-character national item, the national LOW-VALUE "C".
           MOVE N"XY" TO NG1.
           STRING N"XY" LOW-VALUE DELIMITED BY SIZE INTO NG.
           DISPLAY "SN-SEND=[" NG1 "]".
           GOBACK.
END PROGRAM PB1185FDN.
*>--- test
*> id: pb1181-unstring-numeric-literal-delimiter
*> rules: [SR-14.9.48.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR1 (kb/Work PB1181): "Literal-1 and literal-2 shall be literals of the category alphanumeric or
      *> national and shall be neither a figurative constant that begins with the word ALL nor a zero-length
      *> literal." A numeric literal is none of alphanumeric or national. The program compiled and split the sender on
      *> the digit; it is refused at bind (COBOL1651). Every other form of the rule (zero-length, ALL ALL,
      *> boolean, a constant-name) is a row of StringUnstringOperandScreenTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1181NNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(12) VALUE "AB,CD5EF".
       01 A PIC X(4).
       01 B PIC X(4).
       01 C PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING S DELIMITED BY 5 INTO A B C
           STOP RUN.
*>--- test
*> id: pb2586-unstring-alphabetic-delimiter
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2 (kb/Work PB2586): identifier-2 and identifier-3 (the DELIMITED BY identifiers) shall
      *> reference data items of category alphanumeric or national; a PIC A delimiter is category alphabetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "AB CD".
       01 D PIC A VALUE SPACE.
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING A DELIMITED BY D INTO B
           STOP RUN.
*>--- test
*> id: pb2586-unstring-alphabetic-delimiter-in
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2 (kb/Work PB2586): identifier-5 (the DELIMITER IN receiver) shall reference a data item
      *> of category alphanumeric or national; a PIC A receiver is category alphabetic. (SR4 admits alphabetic for
      *> identifier-4, the INTO receiver, which is a different rule.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "AB CD".
       01 DI PIC A.
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING A DELIMITED BY SPACE INTO B DELIMITER IN DI
           STOP RUN.
*>--- test
*> id: pb2586-unstring-alphabetic-function-sender
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2 (kb/Work PB2586): a function-identifier references the unique data item the function
      *> returns. FUNCTION CONCAT over arguments that are all category alphabetic returns an alphabetic value
      *> (15.18.4 rule 3), which is neither category SR2 names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(2) VALUE "AB".
       01 C PIC A(2) VALUE "CD".
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING FUNCTION CONCAT(A C) DELIMITED BY "B" INTO B
           STOP RUN.
*>--- test
*> id: pb2586-unstring-alphabetic-sender
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2 (kb/Work PB2586): "Identifier-1, identifier-2, identifier-3, and identifier-5 shall
      *> reference data items of category alphanumeric or national." Category alphabetic (PIC A) is a category
      *> of its own (8.5.2.1 Table 2), so a PIC A sender offends. The screen matched PicCategory.Alphanumeric,
      *> which the storage model also uses for PIC A, and the program compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(5) VALUE "AB CD".
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING A DELIMITED BY SPACE INTO B
           STOP RUN.
*>--- test
*> id: pb2586-unstring-alphabetic-slice-sender
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
      *> ISO 14.9.48.3 SR2 (kb/Work PB2586) with 8.4.3.3.4 GR6: the unique data item of a reference modification
      *> has the same category as identifier-1 except for the lettered rewrites, none of which names alphabetic,
      *> so a slice of a PIC A item is still category alphabetic and is not a legal sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC A(5) VALUE "AB CD".
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING A(1:3) DELIMITED BY SPACE INTO B
           STOP RUN.
*>--- test
*> id: pb2586_unstring_sr2_category_operands
*> rules: [SR-14.9.48.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB2586. ISO 14.9.48.3 SR2: "Identifier-1, identifier-2, identifier-3, and
      *> identifier-5 shall reference data items of category alphanumeric or national."
      *> Category alphabetic (PIC A) is a category of its own (8.5.2.1 Table 2), so a PIC A
      *> sender, delimiter or DELIMITER IN receiver is refused (the negative corpus,
      *> pb2586-unstring-alphabetic-*). This golden pins the LEGAL side of the same screen,
      *> which the old screen got wrong in one direction or admitted by accident:
      *> - 8.4.3.3.4 GR6 c): a reference-modified slice of a NUMERIC item is category
      *>   alphanumeric, so NUM(2:3) is a legal sender (T1) and NUM(1:1) a legal
      *>   delimiter (T4); the old screen read the whole item's category and refused both.
      *> - 14.9.48.3 SR4: identifier-4 may be category alphabetic, so a PIC A INTO
      *>   receiver is legal (T2) - the rule SR2 must not be confused with.
      *> - 8.5.2.1: an alphanumeric group is category alphanumeric whatever its leaves
      *>   are, so a group holding a PIC A leaf is a legal sender (T3).
      *> - 15.18.4 r3 / 8.4.3.3.4 GR6: FUNCTION CONCAT is alphabetic only when every argument is
      *>   class alphabetic, and an alphabetic slice stays alphabetic (kb/Work PB73), so a CONCAT
      *>   mixing a PIC A slice with a PIC X slice is alphanumeric and a legal sender (T5); the
      *>   all-alphabetic twin is the negative pb2586-unstring-alphabetic-function-slice-sender.
      *> Expected values are the GR positions: characters are examined left to right
      *> until the delimiter, the examined characters are moved to the receiver (MOVE
      *> alphanumeric-to-alphanumeric pads with spaces) and the delimiter goes to DELIMITER IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2586SR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(5) VALUE 12345.
       01 SRC2 PIC X(5) VALUE "A1B1C".
       01 SRC3 PIC X(5) VALUE "AB CD".
       01 G.
          05 GA PIC A(2) VALUE "XY".
          05 GB PIC X(3) VALUE "-ZZ".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       01 R3 PIC X(4).
       01 DL PIC X.
       01 RA PIC A(3).
       PROCEDURE DIVISION.
      *> T1 - slice "234" of the numeric item, delimiter "3": R1 "2", DELIMITER IN "3".
           MOVE SPACES TO R1.
           UNSTRING NUM(2:3) DELIMITED BY "3" INTO R1 DELIMITER IN DL.
           DISPLAY "T1 [" R1 "][" DL "]".
      *> T2 - a category alphabetic INTO receiver (SR4): "AB" padded to three positions.
           UNSTRING SRC3 DELIMITED BY SPACE INTO RA.
           DISPLAY "T2 [" RA "]".
      *> T3 - an alphanumeric group holding a PIC A leaf as the sender.
           MOVE SPACES TO R1 R2.
           UNSTRING G DELIMITED BY "-" INTO R1 R2.
           DISPLAY "T3 [" R1 "][" R2 "]".
      *> T4 - the delimiter is a slice of the numeric item: "1".
           MOVE SPACES TO R1 R2 R3.
           UNSTRING SRC2 DELIMITED BY NUM(1:1) INTO R1 R2 R3.
           DISPLAY "T4 [" R1 "][" R2 "][" R3 "]".
      *> T5 - CONCAT(GA(1:1) SRC3(1:2)) is "XAB" (alphanumeric), delimiter "B": R1 "XA".
           MOVE SPACES TO R1.
           UNSTRING FUNCTION CONCAT(GA(1:1) SRC3(1:2)) DELIMITED BY "B" INTO R1.
           DISPLAY "T5 [" R1 "]".
           GOBACK.
END PROGRAM PB2586SR2.
*>--- test
*> id: pb3665-unstring-length-function-delimiter
*> rules: [SR-14.9.48.3-2]
*> portable: unverified
*>---
*> kb/Work PB3665 - the UNSTRING twin of pb3665-string-length-function-delimiter. ISO 14.9.48.3 SR2: identifier-2
*> and identifier-3 "shall reference data items of category alphanumeric or national"; the folded FUNCTION LENGTH
*> is a function-identifier (8.4.3.2.1) of category numeric (15.2 5)), so the statement is refused. It was
*> refused already, but as "a numeric literal" under SR1; the function is an identifier, so the diagnostic now
*> names SR2 and the category. Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665UL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC X(3).
          05 G-B PIC X(4).
       01 S PIC X(8) VALUE "ab7cd7ef".
       01 R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING S DELIMITED BY FUNCTION LENGTH(G) INTO R
           STOP RUN.
