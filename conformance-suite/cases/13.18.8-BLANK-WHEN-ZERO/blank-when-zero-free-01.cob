*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb510-blank-when-zeros
*> rules: [FMT-13.18.8.2]
*> portable: unverified
*>---
      *> ISO 13.18.8.2 prints "BLANK WHEN ZERO" with BLANK and ZERO underlined: ZERO is a KEYWORD of the
      *> clause (5.2.2 "They are required in order to select the functionality associated with that
      *> keyword"), not the figurative constant, and ZEROS is a different reserved word (8.9). The
      *> spellings are interchangeable only where the figurative constant itself is written (8.3.3.6.2).
      *> kb/Work PB510: the lexer folded ZERO/ZEROS/ZEROES into ONE token, so this compiled at every
      *> edition and blanked the item. Refused COBOL2418.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB510N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 9(3) BLANK WHEN ZEROS.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO B1
           DISPLAY "[" B1 "]"
           STOP RUN.
*>--- test
*> id: pb508_blank_when_zero_national
*> rules: [GR-13.18.8.4-1, GR-13.18.8.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB508 - BLANK WHEN ZERO on a category-numeric item of USAGE NATIONAL.
*>
*> ISO/IEC 1989:2023 13.18.8.3 SR2: "The subject of the entry shall be implicitly or explicitly described as usage
*> display or usage national." So PIC 9(5) USAGE NATIONAL BLANK WHEN ZERO is legal, and it is exactly the shape
*> 13.18.8.4 GR2 is written about: "If the subject of the entry is described by its picture character-string as
*> category numeric, the BLANK WHEN ZERO clause defines the item as numeric-edited." GR2's condition is the PICTURE
*> character-string's category; it does not mention the usage, so the display twin and the national item are
*> defined numeric-edited alike. The promotion once tested usage display alone, which would have left the national
*> item a plain numeric one that never blanks.
*>
*> GR1: "When the BLANK WHEN ZERO clause is specified for a data item, the content of the data item is set to all
*> spaces when the item is a receiving operand and the value being stored is zero."
*>
*> Each expected line below is derived from those two rules, not read off a run:
*>   MOVE 0 TO WS-NAT WS-DSP   zero is stored in both: GR1 sets each to all spaces, five national / alphanumeric
*>                             space characters, so the first line shows five spaces inside each bracket pair
*>                             (the national item blanks exactly as its display twin does).
*>   MOVE 12 TO WS-NAT         12 is not zero, so GR1 does not apply; the item is numeric-edited with picture 9(5)
*>                             (GR2) and editing a value with five digit positions gives the zero-filled "00012".
*>   MOVE WS-NAT TO WS-OUT     14.9.25.4 GR6 d) 1: "If the category of the sending operand is numeric-edited, ...
*>                             de-editing establishes the operand's numeric value", 12, so a PIC 9(5) receiver
*>                             holds "00012".
*> The refused companion is pb508_blank_when_zero_national_resultant (an arithmetic resultant of category
*> numeric-edited is a syntax-rule violation, which is only true if GR2 defined the item numeric-edited).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB508BWZN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-NAT PIC 9(5) USAGE NATIONAL BLANK WHEN ZERO.
01 WS-DSP PIC 9(5) BLANK WHEN ZERO.
01 WS-OUT PIC 9(5).
PROCEDURE DIVISION.
MAIN.
    MOVE 0 TO WS-NAT WS-DSP
    DISPLAY "N=[" WS-NAT "] D=[" WS-DSP "]"
    MOVE 12 TO WS-NAT
    DISPLAY "N=[" WS-NAT "]"
    MOVE WS-NAT TO WS-OUT
    DISPLAY "O=[" WS-OUT "]"
    GOBACK.
END PROGRAM PB508BWZN.
*>--- test
*> id: pb508_blank_when_zero_national_resultant
*> rules: [GR-13.18.8.4-2]
*> portable: unverified
*>---
*> kb/Work PB508 - the refused companion of pb508_blank_when_zero_national.
*>
*> ISO/IEC 1989:2023 13.18.8.4 GR2: "If the subject of the entry is described by its picture character-string as
*> category numeric, the BLANK WHEN ZERO clause defines the item as numeric-edited." WS-NAT is category numeric by
*> its picture character-string and legal by 13.18.8.3 SR2 (usage national), so GR2 defines it numeric-edited.
*> 14.9.2.3 SR2: "Identifier-1 and identifier-2 shall reference numeric data items." A numeric-edited item is not a
*> numeric data item, so ADD 1 TO WS-NAT violates SR2 - COBOL1675. That refusal can only fire if the promotion
*> reached the national usage: were the item left a plain category-numeric one, this program would compile and
*> add. The same program with the usage display refuses identically (the display twin is the control).
*> Refused at every edition that has national data; below COBOL-2002 the USAGE NATIONAL item is itself refused
*> (pb646-national-form-numeric-at-85).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB508BWZR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-NAT PIC 9(5) USAGE NATIONAL BLANK WHEN ZERO.
PROCEDURE DIVISION.
MAIN.
    ADD 1 TO WS-NAT
    STOP RUN.
*>--- test
*> id: pb507-blank-when-zero-binary
*> rules: [SR-13.18.8.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.8.3 SR2: "The subject of the entry shall be implicitly or explicitly described as usage
      *> display or usage national." WS-COMP is USAGE COMP (binary). Before the screen the clause was silently
      *> ignored - a zero store displayed 00000, not spaces (kb/Work PB507). 85-era; all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB507BWB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMP PIC 9(5) USAGE COMP BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO WS-COMP
           DISPLAY "[" WS-COMP "]"
           STOP RUN.
